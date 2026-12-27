-- phân tích thêm, chỉ tính khoản đã đóng sổ (bỏ Current vì chưa biết kết quả)

-- q7: nợ xấu theo năm giải ngân
select
    d.year,
    count(*) as closed_loans,
    round(avg(f.int_rate_pct), 2) as avg_int_rate_pct,
    round(100.0 * sum(f.is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans f
join dim_date d on f.issue_date = d.issue_date
where f.loan_status != 'Current'
group by d.year
order by d.year;

-- q8: nợ xấu theo dti
select
    case
        when dti <= 10 then '1. <= 10'
        when dti <= 15 then '2. 10 - 15'
        when dti <= 20 then '3. 15 - 20'
        when dti <= 25 then '4. 20 - 25'
        else '5. > 25'
    end as dti_band,
    count(*) as closed_loans,
    round(100.0 * sum(is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans
where loan_status != 'Current'
group by dti_band
order by dti_band;

-- q9: nợ xấu theo trạng thái xác minh thu nhập
select
    b.verification_status,
    count(*) as closed_loans,
    round(avg(f.int_rate_pct), 2) as avg_int_rate_pct,
    round(avg(f.loan_amnt), 0) as avg_loan_amnt,
    round(100.0 * sum(f.is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans f
join dim_borrower b on f.member_id = b.member_id
where f.loan_status != 'Current'
group by b.verification_status
order by bad_loan_rate_pct;

-- q10: nợ xấu theo số tiền vay
select
    case
        when loan_amnt <= 5000 then '1. <= 5K'
        when loan_amnt <= 10000 then '2. 5K - 10K'
        when loan_amnt <= 15000 then '3. 10K - 15K'
        when loan_amnt <= 20000 then '4. 15K - 20K'
        else '5. > 20K'
    end as loan_size_band,
    count(*) as closed_loans,
    round(100.0 * sum(is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans
where loan_status != 'Current'
group by loan_size_band
order by loan_size_band;

-- q11: người thiếu emp_length có nợ xấu cao hơn không
select
    case when b.emp_length = 'Unknown' then 'Thiếu emp_length' else 'Có emp_length' end as employment_info,
    count(*) as closed_loans,
    round(100.0 * sum(f.is_bad_loan) / count(*), 2) as bad_loan_rate_pct
from fact_loans f
join dim_borrower b on f.member_id = b.member_id
where f.loan_status != 'Current'
group by employment_info;

-- q12: tiền thu về so với tiền giải ngân, khoản tốt và khoản nợ xấu
select
    loan_group,
    count(*) as closed_loans,
    round(sum(funded_amnt) / 1000000.0, 2) as funded_M,
    round(sum(total_pymnt) / 1000000.0, 2) as paid_back_M,
    round(sum(total_pymnt) / sum(funded_amnt), 3) as paid_back_per_funded
from fact_loans
where loan_status != 'Current'
group by loan_group;

-- q13: grade x kỳ hạn, tỷ lệ nợ xấu %
select
    grade,
    round(100.0 * sum(case when term_months = 36 then is_bad_loan end)
          / sum(case when term_months = 36 then 1 end), 1) as bad_rate_36m,
    round(100.0 * sum(case when term_months = 60 then is_bad_loan end)
          / sum(case when term_months = 60 then 1 end), 1) as bad_rate_60m,
    count(*) as closed_loans
from fact_loans
where loan_status != 'Current'
group by grade
order by grade;
