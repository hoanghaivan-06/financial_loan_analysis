-- q1: số liệu tổng quan
select
    count(*) as total_loans,
    round(sum(funded_amnt) / 1000000.0, 2) as total_funded_M,
    round(sum(total_pymnt) / 1000000.0, 2) as total_received_M,
    sum(is_bad_loan) as bad_loans,
    round(100.0 * sum(is_bad_loan) / count(*), 2) as bad_loan_rate_all_pct,
    -- tỷ lệ nợ xấu khi bỏ các khoản Current (chưa biết kết quả)
    round(100.0 * sum(is_bad_loan) / sum(case when loan_status != 'Current' then 1 else 0 end), 2) as bad_loan_rate_closed_pct,
    round(avg(int_rate_pct), 2) as avg_int_rate_pct,
    round(avg(dti), 2) as avg_dti
from fact_loans;

-- q2: nợ xấu theo grade
select
    g.grade,
    g.risk_group,
    count(*) as total_loans,
    round(sum(f.funded_amnt) / 1000000.0, 2) as funded_M,
    round(avg(f.int_rate_pct), 2) as avg_int_rate_pct,
    round(100.0 * sum(f.is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans f
join dim_grade g on f.grade = g.grade
group by g.grade, g.risk_group, g.grade_order
order by g.grade_order;

-- q3: so sánh kỳ hạn 36 và 60 tháng
select
    term_months,
    count(*) as total_loans,
    round(sum(funded_amnt) / 1000000.0, 2) as funded_M,
    round(avg(int_rate_pct), 2) as avg_int_rate_pct,
    round(100.0 * sum(is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans
group by term_months
order by term_months;

-- q4: mục đích vay
select
    purpose,
    count(*) as total_loans,
    round(100.0 * count(*) / (select count(*) from fact_loans), 2) as share_of_loans_pct,
    round(sum(funded_amnt) / 1000000.0, 2) as funded_M,
    round(100.0 * sum(is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans
group by purpose
order by bad_loan_rate_pct desc;

-- q5: tăng trưởng giải ngân theo tháng trong năm 2011 (mom)
with monthly_2011 as (
    select
        d.year_month,
        count(*) as total_loans,
        round(sum(f.funded_amnt) / 1000000.0, 2) as funded_M,
        round(100.0 * sum(f.is_bad_loan) / count(*), 2) as bad_loan_rate_pct
    from fact_loans f
    join dim_date d on f.issue_date = d.issue_date
    where d.year = 2011
    group by d.year_month
)
select
    year_month,
    total_loans,
    funded_M,
    lag(funded_M) over (order by year_month) as prev_month_funded_M,
    round(100.0 * (funded_M - lag(funded_M) over (order by year_month))
          / lag(funded_M) over (order by year_month), 2) as mom_growth_pct,
    bad_loan_rate_pct
from monthly_2011
order by year_month;

-- q6: nợ xấu theo nhóm thu nhập
select
    b.income_tier,
    count(*) as total_loans,
    round(sum(f.funded_amnt) / 1000000.0, 2) as funded_M,
    round(avg(f.dti), 2) as avg_dti,
    round(100.0 * sum(f.is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans f
join dim_borrower b on f.member_id = b.member_id
group by b.income_tier
order by b.income_tier;
