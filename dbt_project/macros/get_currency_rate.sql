{% macro get_currency_rate(currency, as_of_date) -%}
    /* Placeholder for FX logic.
       Replace with a seed or source table look-up if you have FX rates.
       Default: 1.0 for USD; else null (will be handled). */
    case
      when {{ currency }} = 'USD' then 1.0
      else null
    end
{%- endmacro %}
