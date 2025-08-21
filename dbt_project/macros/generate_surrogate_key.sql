{% macro generate_surrogate_key(cols) -%}
    -- portable stable hash
    md5(concat_ws('||', {{ cols | map('string') | join(', ') }}))
{%- endmacro %}
