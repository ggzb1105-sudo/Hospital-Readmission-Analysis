create database if not exists hospital_analysis;
use hospital_analysis;

/* 建表 */

create table if not exists patients (
    -- 完全按照CSV顺序
    encounter_id INT PRIMARY KEY,
    patient_nbr INT,
    race VARCHAR(50),
    gender VARCHAR(10),
    age VARCHAR(20),
    weight VARCHAR(10),
    admission_type_id INT,
    discharge_disposition_id INT,
    admission_source_id INT,
    time_in_hospital INT,
    payer_code VARCHAR(20),
    medical_specialty VARCHAR(100),
    num_lab_procedures INT,
    num_procedures INT,
    num_medications INT,
    number_outpatient INT,
    number_emergency INT,
    number_inpatient INT,
    diag_1 VARCHAR(20),
    diag_2 VARCHAR(20),
    diag_3 VARCHAR(20),
    number_diagnoses INT,
    max_glu_serum VARCHAR(20),
    A1Cresult VARCHAR(20),
    metformin VARCHAR(20),
    repaglinide VARCHAR(20),
    nateglinide VARCHAR(20),
    chlorpropamide VARCHAR(20),
    glimepiride VARCHAR(20),
    acetohexamide VARCHAR(20),
    glipizide VARCHAR(20),
    glyburide VARCHAR(20),
    tolbutamide VARCHAR(20),
    pioglitazone VARCHAR(20),
    rosiglitazone VARCHAR(20),
    acarbose VARCHAR(20),
    miglitol VARCHAR(20),
    troglitazone VARCHAR(20),
    tolazamide VARCHAR(20),
    examide VARCHAR(20),
    citoglipton VARCHAR(20),
    insulin VARCHAR(20),
    `glyburide-metformin` VARCHAR(20),
    `glipizide-metformin` VARCHAR(20),
    `glimepiride-pioglitazone` VARCHAR(20),
    `metformin-rosiglitazone` VARCHAR(20),
    `metformin-pioglitazone` VARCHAR(20),
    `change` VARCHAR(20),
    diabetesMed VARCHAR(20),
    readmitted VARCHAR(20)
);

select
    *
from patients;

/* 计算住院率 */

select
    round(sum(case when readmitted != 'NO' then 1 else 0 end) / count(*), 4) as overall_readmission_rate
from patients;

/* 计算各个年龄段入院率 */

select
    age,
    count(*) as total_patient,
    sum(case when readmitted = '<30' or readmitted = '>30' then 1 else 0 end) readmitted_patient,
    round(sum(case when readmitted != 'NO' then 1 else 0 end) / count(*),4) as readmitted_rate,
    round(sum(case when readmitted = '<30' then 1 else 0 end) / count(*),4) as readmitted_rate_highrisk,
    round(sum(case when readmitted = '>30' then 1 else 0 end) / count(*),4) as readmitted_rate_lowrisk
from patients
group by
    age
having count(*) > 50
order by readmitted_rate desc;


/* 住院天数 vs 再入院 */

    /* 整体平均再入院率 */

select
    round(sum(case when readmitted != 'NO'  then 1 else 0 end) / count(*),4) as avg_readmitted_rate
from patients;

    /* 细分再住院率 */

select
    time_in_hospital,
    count(*) as total_patient,
    sum(case when readmitted != 'NO'  then 1 else 0 end) readmitted_patient,
    round(sum(case when readmitted != 'NO' then 1 else 0 end) * 1.0 / count(*),4) as readmitted_rate_by_day,
    round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / count(*),
            4
    ) as readmission_rate_by_day_highrisk,
    round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / count(*),
            4
    ) as readmission_rate_by_day_lowrisk
from patients
group by
    time_in_hospital
having
    count(*) > 50
    order by
        time_in_hospital;

    /* 分箱统计再住院率 */

select
    case
        when time_in_hospital between 0 and 5 then '0-5'
        when time_in_hospital between 6 and 10 then '6-10'
        when time_in_hospital between 11 and 15 then '11-15'
    end as readmitted_group_by_day,
    count(*) as total_patient,
    sum(case when readmitted != 'NO'  then 1 else 0 end) readmitted_patient_group_by_day,
    round(sum(case when readmitted != 'NO' then 1 else 0 end) * 1.0 / count(*),4) as readmitted_rate_group_by_day,
    round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / count(*),
            4
    ) as readmission_rate_group_by_day_highrisk,
    round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / count(*),
            4
    ) as readmission_rate_group_by_day_lowrisk
from patients
group by
    readmitted_group_by_day
order by
    readmitted_rate_group_by_day;

/* 药物使用量是否与再入院相关？ */

    /* 细分再住院率 */

select num_medications,
       count(*) as total_patient,
       sum(case when readmitted = '<30' or readmitted = '>30' then 1 else 0 end) readmitted_patient,
       round(
             sum(case when readmitted != 'NO' then 1 else 0 end) * 1.0 / count(*) ,
             4
       ) as readmitted_rate_by_medication,
       round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_medication_highrisk,
       round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_medication_lowrisk
from patients
group by num_medications
order by readmitted_rate_by_medication desc;

    /* 分箱统计再住院率 */

select
    case
        when num_medications between 1 and 10 then '1-10'
        when num_medications between 11 and 20 then '11-20'
        when num_medications between 21 and 30 then '21-30'
        when num_medications between 31 and 40 then '31-40'
        when num_medications between 41 and 50 then '41-50'
        when num_medications between 51 and 60 then '51-60'
        when num_medications between 61 and 70 then '61-70'
        when num_medications between 1 and 10 then '71-80'
        when num_medications > 80 then '80+'
    end as num_medications_group,
    count(*) as total_patient,
    sum(case when readmitted = '<30' or readmitted = '>30' then 1 else 0 end) readmitted_patient,
    round(
             sum(case when readmitted != 'NO' then 1 else 0 end) * 1.0 / count(*) ,
             4
       ) as readmitted_rate_by_medication,
       round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_medication_highrisk,
       round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_medication_lowrisk
from patients
group by
    num_medications_group
having
    num_medications_group != '80+';

/* 男性 vs 女性再入院率 */

select gender,
       count(*)                                                             as total_patient,
       sum(case when readmitted != 'NO' then 1 end)                       as readmitted_patient,
       round(
               sum(case when readmitted != 'NO' then 1 else 0 end) * 1.0 / count(*),4
       ) as readmitted_rate,
        round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_gender_highrisk,
       round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / sum(count(*)) over(),
            4
        ) as readmission_rate_by_gender_lowrisk
from patients
where gender != 'Unknown/In'
group by gender
order by readmitted_rate desc;

/* 不同种族再入院率是否不同？ */

    /* 数据预处理 */

update
    patients
set
    race = 'Other'
where
    race = 'Unknown';

select
    race,
    sum(case when readmitted != 'NO' then 1 else 0 end) as readmitted_patient,
    round(count(*) * 1.0 / count(*),4) as readmitted_by_race_rate,
    round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_race_highrisk,
       round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / count(*),
            4
        ) as readmission_rate_by_race_lowrisk
from patients
group by
    race
order by
    readmitted_by_race_rate desc;

/*最容易再入院的患者年龄群体 */

select
    age,
    count(*) AS total_patients,
    round(
        sum(case when readmitted != 'NO' then 1 else 0 end ) * 1.0 / sum(count(*)) over(),
        4
    ) as readmission_rate_by_age,
    round(
            sum(case when readmitted = '<30' then 1 else 0 end) * 1.0 / sum(count(*)) over(),
            4
        ) as readmission_rate_by_age_highrisk,
       round(
            sum(case when readmitted = '>30' then 1 else 0 end) * 1.0 / sum(count(*)) over(),
            4
        ) as readmission_rate_by_age_lowrisk
from patients
where race != '?'
group by
    age
order by
    readmission_rate_by_age desc;

/* 多变量分析均有分箱操作 */

/* age + gender */

select
    age,
    gender,
    count(*) as total_patients,
    sum(case when readmitted != 'NO' then 1 else 0 end) readmitted_patient,
    round(
            sum(case when readmitted != 'NO' then 1 else 0 end) / count(*),
            4
    ) as readmitted_rate,
    sum(case when readmitted = '<30' then 1 else 0 end) readmitted_patient_highrisk,
    round(
            sum(case when readmitted = '<30' then 1 else 0 end) / count(*),
            4
    ) as readmitted_rate_highrisk,
    sum(case when readmitted = '>30' then 1 else 0 end) readmitted_patient_lowrisk,
    round(
            sum(case when readmitted = '>30' then 1 else 0 end) / count(*),
            4
    ) as readmitted_rate_lowrisk
from patients
group by
    age, gender
having
    gender != 'Unknown/In';

/* number_inpatient + time_in_hospital */

select
    case
        when number_inpatient between 0 and 5 then '0-5'
        when number_inpatient between 6 and 10 then '6-10'
        when number_inpatient between 11 and 15 then '11-15'
        when number_inpatient > 15 then '15+'
    end as number_inpatient_group,
    case
        when time_in_hospital between 0 and 5 then '0-5'
        when time_in_hospital between 6 and 10 then '6-10'
        when time_in_hospital between 11 and 15 then '11-15'
        when time_in_hospital > 15 then '15+'
    end as time_in_hospital_group,
    count(*) as total_patient,
    sum(case when readmitted != 'NO' then 1 else 0 end) as readmitted_patient,
    round(sum(case when readmitted != 'NO' then 1 else 0 end) / count(*),4) as readmitted_rate,
    sum(case when readmitted = '<30' then 1 else 0 end) readmitted_patient_highrisk,
    round(sum(case when readmitted = '<30' then 1 else 0 end) / count(*),4) as readmitted_rate_highrisk,
    sum(case when readmitted = '>30' then 1 else 0 end) readmitted_patient_lowrisk,
    round(sum(case when readmitted = '>30' then 1 else 0 end) / count(*),4) as readmitted_rate_lowrisk
from patients
group by
    number_inpatient_group,
    time_in_hospital_group
having
    total_patient > 50
order by readmitted_rate desc;

/* age+num_medications */

select
age,
case
        when num_medications between 1 and 10 then '1-10'
        when num_medications between 11 and 20 then '11-20'
        when num_medications between 21 and 30 then '21-30'
        when num_medications between 31 and 40 then '31-40'
        when num_medications between 41 and 50 then '41-50'
        when num_medications between 51 and 60 then '51-60'
        when num_medications between 61 and 70 then '61-70'
        when num_medications between 1 and 10 then '71-80'
        when num_medications > 80 then '80+'
    end as num_medications_group,
    count(*) as total_patient,
    sum(case when readmitted != 'NO' then 1 else 0 end) as readmitted_patient_by_age_num_medications,
    round(sum(case when readmitted != 'NO' then 1 else 0 end) / count(*),4) as readmitted_rate_by_age_num_medications,
    sum(case when readmitted = '<30' then 1 else 0 end) readmitted_patient_highrisk,
    round(sum(case when readmitted = '<30' then 1 else 0 end) / count(*),4) as readmitted_rate_highrisk_by_age_num_medications,
    sum(case when readmitted = '>30' then 1 else 0 end) readmitted_patient_lowrisk_by_age_num_medications,
    round(sum(case when readmitted = '>30' then 1 else 0 end) / count(*),4) as readmitted_rate_lowrisk_by_age_num_medications
from patients
group by
    age,num_medications
having
    total_patient > 50;



/* age + number_inpatient + time_in_hospital */

select
    age,
    case
        when number_inpatient between 0 and 5 then '0-5'
        when number_inpatient between 6 and 10 then '6-10'
        when number_inpatient between 11 and 15 then '11-15'
        when number_inpatient > 15 then '15+'
    end as number_inpatient_group,

    case
        when time_in_hospital between 0 and 5 then '0-5'
        when time_in_hospital between 6 and 10 then '6-10'
        when time_in_hospital between 11 and 15 then '11-15'
        when time_in_hospital > 15 then '15+'
    end as time_in_hospital_group,
    count(*) as total_patient,
    sum(case when readmitted != 'NO' then 1 else 0 end) as readmitted_patient_by_age_number_inpatient_time_in_hospital,
    round(sum(case when readmitted != 'NO' then 1 else 0 end) / count(*),4) as readmitted_rate_by_age_number_inpatient_time_in_hospital,
    sum(case when readmitted = '<30' then 1 else 0 end) readmitted_patient_highrisk_by_age_number_inpatient_time_in_hospital,
    round(sum(case when readmitted = '<30' then 1 else 0 end) / count(*),4) as readmitted_rate_highrisk_by_age_number_inpatient_time_in_hospital,
    sum(case when readmitted = '>30' then 1 else 0 end) readmitted_patient_lowrisk_by_age_number_inpatient_time_in_hospital,
    round(sum(case when readmitted = '>30' then 1 else 0 end) / count(*),4) as readmitted_rate_lowrisk_by_age_number_inpatient_time_in_hospital
from patients
group by
    age,
    number_inpatient_group,
    time_in_hospital_group
having
total_patient > 50
order by
    readmitted_rate_by_age_number_inpatient_time_in_hospital desc;

