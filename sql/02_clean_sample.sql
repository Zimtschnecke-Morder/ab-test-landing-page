-- Чистая выборка для анализа: одна строка = один пользователь.
--
-- Исключаю пользователей, у которых есть хотя бы одна несогласованная запись
-- (группа не совпадает со страницей): они либо видели обе версии страницы,
-- либо у них сломана запись о группе. Для таких пользователей нельзя честно сказать,
-- какая версия повлияла на покупку.
-- У оставшихся полных дублей (одинаковые группа и страница) беру первый показ.

create or replace table ab_clean as
with flagged as (
    select
        *,
        ("group" = 'control'   and landing_page = 'old_page')
     or ("group" = 'treatment' and landing_page = 'new_page') as is_consistent
    from ab_data
),
bad_users as (
    select user_id
    from flagged
    group by user_id
    having bool_or(not is_consistent)
)
select
    user_id,
    timestamp,
    cast(timestamp as date) as day,
    "group",
    landing_page,
    converted
from flagged
where user_id not in (select user_id from bad_users)
qualify row_number() over (partition by user_id order by timestamp) = 1;
