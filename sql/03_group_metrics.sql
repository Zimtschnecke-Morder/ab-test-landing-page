-- Главная метрика теста — конверсия: доля пользователей, которые совершили покупку.

select
    "group",
    count(*)       as users,
    cast(sum(converted) as bigint) as conversions,
    avg(converted) as conversion
from ab_clean
group by "group"
order by "group";
