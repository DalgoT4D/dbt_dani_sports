{{ config(
  materialized='table',
  tags=["state_prog","sheets"]
) }}

with lookup_table as (
    select * from {{ source('intermediate_staging', 'field_coordinator_ngo_lookup') }}
),

state_district_lookup as (
    select * from {{ source('intermediate_staging', 'state_district_lookup') }}
),

base_data as (
    select
        lower(trim(replace(ngo, '_', ' '))) as original_ngo,
        lower(trim(state)) as original_state,
        lower(trim(replace(school, '_', ' '))) as school,
        case 
            when lower(trim(district)) = 'sidhharthnagar' then 'siddharth nagar'
            else lower(trim(district))
        end as corrected_district,
        other_plans,
        lower(trim(replace(field_coordinator, '_', ' '))) as original_field_coordinator,
        class_of_engagement,
        engagement_of_the_day,
        no_of_planned_sessions,
        if_other_write_the_name,
        no_of_planned_activities,
        date_double_click_the_cell_,
        id_of_planned_activities_ex_10_1_3_3_
    from {{ source('state_prog_2023_2025', 'four_states') }}
)

select
    -- Transform to kobo equivalent names using lookup table
    coalesce(lookup.kobo_ngo, b.original_ngo) as ngo,
    -- Use state from lookup table, fallback to original state with corrections
    coalesce(
        lower(state_lookup.state), 
        case 
            when lower(trim(b.original_state)) = 'mp' then 'madhya pradesh'
            when lower(trim(b.original_state)) = 'up' then 'uttar pradesh'
            else lower(trim(b.original_state))
        end
    ) as state,
    lower(trim(replace(b.school, '_', ' '))) as school,
    b.corrected_district as district,
    b.other_plans,
    coalesce(lookup.kobo_field_coordinator, b.original_field_coordinator) as field_coordinator,
    b.class_of_engagement,
    b.engagement_of_the_day,
    b.no_of_planned_sessions,
    b.if_other_write_the_name,
    b.no_of_planned_activities,
    b.date_double_click_the_cell_,
    b.id_of_planned_activities_ex_10_1_3_3_
from base_data b
left join lookup_table lookup 
    on b.original_field_coordinator = lookup.staging_field_coordinator 
    and b.original_ngo = lookup.staging_ngo
left join state_district_lookup state_lookup
    on lower(state_lookup.district) = b.corrected_district
