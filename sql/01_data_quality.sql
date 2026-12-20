-- Проверка качества данных перед анализом.
-- Одна строка в ab_data = один показ посадочной страницы пользователю.
-- В правильной записи группа и страница совпадают:
--   control   -> old_page (старая страница)
--   treatment -> new_page (новая страница)

-- 1. Сколько всего записей и уникальных пользователей
select
    count(*)                as rows_cnt,
    count(distinct user_id) as users_cnt,
    min(timestamp)          as first_ts,
    max(timestamp)          as last_ts
from ab_data;

-- 2. Распределение записей по группе и странице
select
    "group",
    landing_page,
    count(*)       as rows_cnt,
    avg(converted) as conversion
from ab_data
group by all
order by all;

-- 3. Пользователи с несколькими записями и что с ними не так
with flagged as (
    select
        *,
        ("group" = 'control'   and landing_page = 'old_page')
     or ("group" = 'treatment' and landing_page = 'new_page') as is_consistent
    from ab_data
)
select
    user_id,
    count(*)                                         as rows_cnt,
    count(*) filter (where is_consistent)            as consistent_rows,
    count(*) filter (where not is_consistent)        as inconsistent_rows,
    count(distinct landing_page)                     as pages_seen
from flagged
group by user_id
having count(*) > 1;

-- 4. Сводка: что именно видели пользователи с несогласованными записями
with flagged as (
    select
        *,
        ("group" = 'control'   and landing_page = 'old_page')
     or ("group" = 'treatment' and landing_page = 'new_page') as is_consistent
    from ab_data
),
per_user as (
    select
        user_id,
        bool_or(not is_consistent)   as has_inconsistent,
        count(distinct landing_page) as pages_seen,
        count(distinct "group")      as groups_seen
    from flagged
    group by user_id
)
select
    case
        when pages_seen = 2 then 'видел обе страницы'
        when groups_seen = 2 then 'одна страница, но две разные группы в логе'
        else 'прочее'
    end           as problem,
    count(*)      as users_cnt
from per_user
where has_inconsistent
group by all
order by users_cnt desc;
