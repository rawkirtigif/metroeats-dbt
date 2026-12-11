-- Calendar dimension, one row per day between the project variables calendar_start and calendar_end.
-- Smart key (YYYYMMDD) because a calendar never changes, so no surrogate is needed.
with spine as (
    {{ date_spine(var('calendar_start'), var('calendar_end')) }}
),

parts as (
    select
        calendar_date,
        extract(year from calendar_date)    as year_number,
        extract(month from calendar_date)   as month_number,
        extract(day from calendar_date)     as day_of_month,
        extract(quarter from calendar_date) as quarter_number,
        {{ iso_dow('calendar_date') }}      as day_of_week_number
    from spine
)

select
    cast(year_number * 10000 + month_number * 100 + day_of_month as integer) as date_key,
    calendar_date                                                              as full_date,
    cast(day_of_week_number as integer)                                        as day_of_week_number,
    case day_of_week_number
        when 1 then 'Monday'   when 2 then 'Tuesday' when 3 then 'Wednesday'
        when 4 then 'Thursday' when 5 then 'Friday'  when 6 then 'Saturday'
        else 'Sunday'
    end                                                                        as day_name,
    (day_of_week_number >= 6)                                                  as is_weekend,
    cast(month_number as integer)                                              as month_number,
    case month_number
        when 1 then 'January'   when 2 then 'February' when 3 then 'March'
        when 4 then 'April'     when 5 then 'May'      when 6 then 'June'
        when 7 then 'July'      when 8 then 'August'   when 9 then 'September'
        when 10 then 'October'  when 11 then 'November' else 'December'
    end                                                                        as month_name,
    cast(quarter_number as integer)                                            as quarter_number,
    'Q' || cast(quarter_number as varchar)                                     as quarter_label,
    cast(year_number as integer)                                               as year_number,
    cast(year_number as varchar) || '-' || lpad(cast(month_number as varchar), 2, '0') as year_month
from parts
