-- làm sạch dữ liệu từ bảng raw_loans rồi tách thành star schema

drop table if exists fact_loans;
drop table if exists dim_date;
drop table if exists dim_borrower;
drop table if exists dim_grade;

-- bảng fact: mỗi dòng là 1 khoản vay
create table fact_loans as
select
    cast(id as integer) as loan_id,
    cast(member_id as integer) as member_id,
    issue_date,
    grade,
    sub_grade,
    purpose,
    -- term đang là " 36 months" nên phải bỏ chữ đi
    cast(replace(trim(term), ' months', '') as integer) as term_months,
    cast(loan_amnt as real) as loan_amnt,
    cast(funded_amnt as real) as funded_amnt,
    cast(installment as real) as installment,
    cast(replace(int_rate, '%', '') as real) as int_rate_pct,
    cast(dti as real) as dti,
    case
        when revol_util is null or trim(revol_util) = '' then null
        else cast(replace(revol_util, '%', '') as real)
    end as revol_util_pct,
    cast(total_pymnt as real) as total_pymnt,
    cast(recoveries as real) as recoveries,
    loan_status,
    case when loan_status = 'Charged Off' then 1 else 0 end as is_bad_loan,
    case when loan_status = 'Charged Off' then 'Bad Loan' else 'Good Loan' end as loan_group
from raw_loans
where id is not null
  and issue_date is not null;

-- bảng ngày tháng
create table dim_date as
select distinct
    issue_date,
    cast(strftime('%Y', issue_date) as integer) as year,
    'Q' || ((cast(strftime('%m', issue_date) as integer) - 1) / 3 + 1) as quarter,
    cast(strftime('%m', issue_date) as integer) as month,
    strftime('%Y-%m', issue_date) as year_month
from fact_loans
order by issue_date;

-- bảng người vay, gộp NONE vào OTHER, chia nhóm thu nhập
create table dim_borrower as
select distinct
    cast(member_id as integer) as member_id,
    addr_state,
    case
        when home_ownership in ('NONE', 'OTHER') or home_ownership is null then 'OTHER'
        else home_ownership
    end as home_ownership,
    coalesce(nullif(trim(emp_length), ''), 'Unknown') as emp_length,
    cast(annual_inc as real) as annual_inc,
    case
        when cast(annual_inc as real) < 40000 then '1. Under 40K'
        when cast(annual_inc as real) < 70000 then '2. 40K - 70K'
        when cast(annual_inc as real) < 100000 then '3. 70K - 100K'
        else '4. Over 100K'
    end as income_tier,
    verification_status,
    coalesce(cast(pub_rec_bankruptcies as integer), 0) as pub_rec_bankruptcies
from raw_loans
where member_id is not null;

-- bảng grade, thêm thứ tự A -> G để sắp xếp trong power bi
create table dim_grade (
    grade text primary key,
    grade_order integer,
    risk_group text
);

insert into dim_grade (grade, grade_order, risk_group) values
    ('A', 1, 'Low Risk (A-B)'),
    ('B', 2, 'Low Risk (A-B)'),
    ('C', 3, 'Medium Risk (C-D)'),
    ('D', 4, 'Medium Risk (C-D)'),
    ('E', 5, 'High Risk (E-G)'),
    ('F', 6, 'High Risk (E-G)'),
    ('G', 7, 'High Risk (E-G)');
