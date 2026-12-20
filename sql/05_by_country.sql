-- Конверсия по странам: вдруг новая страница работает лучше хотя бы в одной из них.
-- Страна пользователя лежит в отдельной таблице countries.

select
    c.country,
    a."group",
    count(*)         as users,
    cast(sum(a.converted) as bigint) as conversions,
    avg(a.converted) as conversion
from ab_clean a
join countries c using (user_id)
group by all
order by c.country, a."group";
