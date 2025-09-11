{{ config(
    materialized='table',
    tags=['prod', 'comparison', 'plan_vs_execution']
) }}

with planned as (
    select
        field_coordinator,
        ngo,
        state,
        district,
        sum(case when no_of_planned_sessions ~ '^[0-9]+$' then cast(no_of_planned_sessions as int) else 0 end) as total_planned_sessions,
        sum(case when no_of_planned_activities ~ '^[0-9]+$' then cast(no_of_planned_activities as int) else 0 end) as total_planned_activities,
        count(*) as planning_records_count,
        count(distinct school) as planned_schools_count
    from {{ ref('staging_state_sheet') }}
    where field_coordinator is not null 
      and field_coordinator != ''
      and ngo is not null 
      and ngo != ''
    group by field_coordinator, ngo, state, district
),

executed as (
    select
        field_educator_name as field_coordinator,
        ngo_name as ngo,
        state,
        district,
        count(*) as total_executed_visits,
        sum(case when sessions_count_raw ~ '^[0-9]+$' then cast(sessions_count_raw as int) else 1 end) as total_executed_sessions,
        count(distinct form_date_raw) as unique_visit_dates,
        count(distinct school_name) as executed_schools_count
    from {{ ref('kobo_clean') }}
    where field_educator_name is not null 
      and field_educator_name != ''
      and ngo_name is not null 
      and ngo_name != ''
    group by field_educator_name, ngo_name, state, district
)

select
    coalesce(e.field_coordinator, p.field_coordinator) as field_coordinator,
    coalesce(e.ngo, p.ngo) as ngo,
    coalesce(e.state, p.state) as state,
    coalesce(e.district, p.district) as district,
    
    -- Planned metrics
    p.total_planned_sessions,
    p.total_planned_activities,
    p.planning_records_count,
    p.planned_schools_count,
    
    -- Executed metrics
    e.total_executed_visits,
    e.total_executed_sessions,
    e.unique_visit_dates,
    e.executed_schools_count,
    
    -- Flags
    case when p.field_coordinator is null then 'execution_only'
         when e.field_coordinator is null then 'planned_only'
         else 'both' 
    end as record_type
    
from executed e
full outer join planned p 
    on e.field_coordinator = p.field_coordinator 
    and e.ngo = p.ngo
    and e.state = p.state
    and e.district = p.district
order by field_coordinator, ngo, state, district