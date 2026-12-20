-- Конверсия по дням и накопленным итогом — чтобы проверить,
-- не меняется ли эффект со временем (например, эффект новизны в первые дни).
-- Первый и последний день теста неполные (тест начался и закончился около 13:40).

with daily as (
    select
        day,
        "group",
        count(*)       as users,
        cast(sum(converted) as bigint) as conversions
    from ab_clean
    group by all
)
select
    day,
    "group",
    users,
    conversions,
    conversions / users                                               as conversion,
    sum(users)       over (partition by "group" order by day)         as cum_users,
    sum(conversions) over (partition by "group" order by day)         as cum_conversions
from daily
order by day, "group";
