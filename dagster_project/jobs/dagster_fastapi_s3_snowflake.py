# file: dagster_fastapi_s3_snowflake.py

import os
from datetime import datetime
import threading
import requests
import boto3
import pandas as pd
import snowflake.connector

from fastapi import FastAPI
from fastapi.responses import FileResponse
from uvicorn import Config, Server

from dagster import op, job, ScheduleDefinition, repository, get_dagster_logger

# =====================================================
# ------------------- CONFIG --------------------------
# =====================================================

AWS_ACCESS_KEY = os.environ.get("AWS_ACCESS_KEY")
AWS_SECRET_KEY = os.environ.get("AWS_SECRET_KEY")
AWS_REGION = os.environ.get("AWS_REGION", "eu-north-1")
S3_BUCKET = os.environ.get("S3_BUCKET", "ecommercdatasets")

SNOWFLAKE_ACCOUNT = os.environ.get("SNOWFLAKE_ACCOUNT")
SNOWFLAKE_USER = os.environ.get("SNOWFLAKE_USER")
SNOWFLAKE_PASSWORD = os.environ.get("SNOWFLAKE_PASSWORD")
SNOWFLAKE_WAREHOUSE = os.environ.get("SNOWFLAKE_WAREHOUSE")
SNOWFLAKE_DATABASE = os.environ.get("SNOWFLAKE_DATABASE")
SNOWFLAKE_SCHEMA = os.environ.get("SNOWFLAKE_SCHEMA")
SNOWFLAKE_ROLE = os.environ.get("SNOWFLAKE_ROLE")

LOCAL_BASE_DIR = os.environ.get(
    "LOCAL_BASE_DIR", r"C:/Users/LENOVO/Downloads/ecommerce_dataset/"
)

FASTAPI_PORT = int(os.environ.get("FASTAPI_PORT", 8000))
FASTAPI_HOST_BIND = os.environ.get("FASTAPI_HOST_BIND", "0.0.0.0")
FASTAPI_HOST_CLIENT = os.environ.get("FASTAPI_HOST_CLIENT", "127.0.0.1")

# =====================================================
# ------------------- FASTAPI HOST -------------------
# =====================================================

def create_fastapi_app():
    app = FastAPI(title="Local E-Commerce Dataset Host")

    def get_latest_folder():
        folders = [
            f for f in os.listdir(LOCAL_BASE_DIR)
            if os.path.isdir(os.path.join(LOCAL_BASE_DIR, f))
        ]
        latest_folder = max(folders, key=lambda f: datetime.strptime(f, "%d-%m-%Y"))
        return os.path.join(LOCAL_BASE_DIR, latest_folder), latest_folder

    @app.get("/latest-files")
    def list_latest_files():
        folder_path, latest_folder = get_latest_folder()
        files = os.listdir(folder_path)
        return {"folder_name": latest_folder, "files": files}

    @app.get("/latest-files/{filename}")
    def get_file(filename: str):
        folder_path, _ = get_latest_folder()
        file_path = os.path.join(folder_path, filename)
        if not os.path.exists(file_path):
            return {"error": "File not found"}
        return FileResponse(file_path)

    return app

def run_fastapi():
    app = create_fastapi_app()
    config = Config(app=app, host=FASTAPI_HOST_BIND, port=FASTAPI_PORT, log_level="info")
    server = Server(config)
    server.run()

# =====================================================
# ------------------- DAGSTER OPS --------------------
# =====================================================

@op
def upload_latest_to_s3():
    logger = get_dagster_logger()
    
    # Start FastAPI in a background thread
    thread = threading.Thread(target=run_fastapi, daemon=True)
    thread.start()
    logger.info(f"FastAPI server started at http://{FASTAPI_HOST_CLIENT}:{FASTAPI_PORT}/latest-files")

    # Fetch latest folder info from API
    api_url = f"http://{FASTAPI_HOST_CLIENT}:{FASTAPI_PORT}/latest-files"
    resp = requests.get(api_url).json()
    latest_folder = resp["folder_name"]
    files = resp["files"]

    # Upload files to S3
    s3_client = boto3.client(
        "s3",
        aws_access_key_id=AWS_ACCESS_KEY,
        aws_secret_access_key=AWS_SECRET_KEY,
        region_name=AWS_REGION
    )

    for file in files:
        file_url = f"{api_url}/{file}"
        local_resp = requests.get(file_url, stream=True)
        s3_key = f"{latest_folder}/{file}"
        logger.info(f"Uploading {file_url} -> s3://{S3_BUCKET}/{s3_key}")
        s3_client.upload_fileobj(local_resp.raw, S3_BUCKET, s3_key)

    return latest_folder

@op
def load_latest_from_s3_to_snowflake(latest_folder):
    logger = get_dagster_logger()

    conn = snowflake.connector.connect(
        user=SNOWFLAKE_USER,
        password=SNOWFLAKE_PASSWORD,
        account=SNOWFLAKE_ACCOUNT,
        warehouse=SNOWFLAKE_WAREHOUSE,
        database=SNOWFLAKE_DATABASE,
        schema=SNOWFLAKE_SCHEMA,
        role=SNOWFLAKE_ROLE
    )
    cur = conn.cursor()

    stage_name = "ECOMMERCE_S3_STAGE"
    cur.execute(f"""
        CREATE STAGE IF NOT EXISTS {stage_name}
        URL='s3://{S3_BUCKET}'
        STORAGE_INTEGRATION = my_s3_integration
        FILE_FORMAT = (TYPE = CSV FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1);
    """)

    s3_client = boto3.client(
        "s3",
        aws_access_key_id=AWS_ACCESS_KEY,
        aws_secret_access_key=AWS_SECRET_KEY,
        region_name=AWS_REGION
    )
    objects = s3_client.list_objects_v2(Bucket=S3_BUCKET, Prefix=latest_folder + "/")
    for obj in objects.get("Contents", []):
        key = obj["Key"]
        filename = os.path.basename(key)
        table_name = os.path.splitext(filename)[0].upper()

        csv_obj = s3_client.get_object(Bucket=S3_BUCKET, Key=key)
        df = pd.read_csv(csv_obj['Body'], nrows=0)
        columns = df.columns
        columns_def = ", ".join([f"{col.upper()} STRING" for col in columns])

        logger.info(f"Creating table {table_name} with columns: {columns_def}")
        cur.execute(f"CREATE TABLE IF NOT EXISTS {table_name} ({columns_def});")
        cur.execute(f"""
            COPY INTO {table_name}
            FROM @{stage_name}/{key}
            FILE_FORMAT=(TYPE=CSV FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1
                         ERROR_ON_COLUMN_COUNT_MISMATCH=FALSE);
        """)
        logger.info(f"Loaded {key} -> {table_name}")

    cur.close()
    conn.close()
    return latest_folder

# =====================================================
# ------------------- DAGSTER JOB --------------------
# =====================================================

@job
def host_upload_s3_to_snowflake():
    latest_folder = upload_latest_to_s3()
    load_latest_from_s3_to_snowflake(latest_folder)

# =====================================================
# ------------------- DAGSTER SCHEDULE --------------------
# =====================================================

hourly_schedule = ScheduleDefinition(
    job=host_upload_s3_to_snowflake,
    cron_schedule="0 * * * *",  # Every hour at minute 0
    execution_timezone="Asia/Kolkata",
    name="hourly_upload_s3_to_snowflake"
)

# =====================================================
# ------------------- DAGSTER REPOSITORY --------------------
# =====================================================

@repository
def ecommerce_repository():
    return [
        host_upload_s3_to_snowflake,
        hourly_schedule
    ]
