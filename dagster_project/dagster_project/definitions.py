# file: dagster_project/definitions.py

from dagster import repository
from jobs.dagster_fastapi_s3_snowflake import host_upload_s3_to_snowflake, hourly_schedule

@repository
def ecommerce_repository():
    return [
        host_upload_s3_to_snowflake,
        hourly_schedule
    ]
