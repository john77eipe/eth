Welcome to your new dbt project!

### Using the starter project

Try running the following commands:
- dbt run
- dbt test

### SQL Commands ran on Snowflake Directly

This probably don't cover every single command like the grants given to SYSADMIN, etc.

```sql
use role ACCOUNTADMIN;
CREATE DATABASE ETH;
CREATE SCHEMA ETH.ETH_SCHEMA;

-- To view the AWS data source description we will connect to: https://registry.opendata.aws/aws-public-blockchain/
-- Command to create a stage connecting to this AWS source data:

-- Command to list the content of the freshly created stage:
--LIST @ETH.ETH_SCHEMA.TEST;

-- After checking the content of that stage you can drop it with the command:
--DROP STAGE ETH.ETH_SCHEMA.TEST;
		
-- Commands to create the actual stages we will use during this course:

CREATE OR REPLACE STAGE ETH.ETH_SCHEMA.CONTRACTS_STAGE
url='s3://aws-public-blockchain/v1.0/eth/contracts'
FILE_FORMAT= (TYPE= 'PARQUET');

CREATE OR REPLACE STAGE ETH.ETH_SCHEMA.TOKEN_TRANSFERS
url='s3://aws-public-blockchain/v1.0/eth/token_transfers'
FILE_FORMAT= (TYPE= 'PARQUET');

CREATE OR REPLACE STAGE ETH.ETH_SCHEMA.TRANSACTIONS
url='s3://aws-public-blockchain/v1.0/eth/transactions'
FILE_FORMAT= (TYPE= 'PARQUET');

-- Commands used to create each source table:

CREATE OR REPLACE TABLE ETH.ETH_SCHEMA.CONTRACTS (
address string,
block_hash string,
block_number int,
block_timestamp TIMESTAMP,
bytecode string,
date date,
last_modified TIMESTAMP
);


CREATE OR REPLACE TABLE ETH.ETH_SCHEMA.TOKEN_TRANSFERS (
BLOCK_HASH STRING,
BLOCK_NUMBER  INT,
BLOCK_TIMESTAMP TIMESTAMP,
DATE DATE,
FROM_ADDRESS STRING,
TO_ADDRESS STRING,
LAST_MODIFIED TIMESTAMP,
LOG_INDEX INT,
TOKEN_ADDRESS STRING,
TRANSACTION_HASH STRING,
VALUE FLOAT
);


CREATE OR REPLACE TABLE ETH.ETH_SCHEMA.TRANSACTIONS (
BLOCK_HASH STRING,
BLOCK_NUMBER INT,
BLOCK_TIMESTAMP TIMESTAMP,
DATE DATE,
FROM_ADDRESS  STRING,ETH
GAS INT,
GAS_PRICE STRING,
HASH STRING,
INPUT STRING,
LAST_MODIFIED TIMESTAMP,
MAX_FEE_PER_GAS STRING,
MAX_PRIORITY_FEE_PER_GAS  STRING,
NONCE STRING,
RECEIPT_CONTRACT_ADDRESS STRING,
RECEIPT_CUMULATIVE_GAS_USED INT,
RECEIPT_EFFECTIVE_GAS_PRICE STRING,
RECEIPT_GAS_USED INT,
RECEIPT_STATUS INT,
TO_ADDRESS STRING,
TRANSACTION_INDEX INT,
TRANSACTION_TYPE INT,
VALUE FLOAT
);

-- Command to setup the month variable that will be used in the next command:


SET CURRENT_MONTH_PATTERN = (Select CONCAT('.*date=',TO_VARCHAR(CURRENT_DATE(),'YYYY-MM'),'.*'));
SELECT $CURRENT_MONTH_PATTERN;



-- ⚠️ Careful if you are on day one of a month, please run the following command to make sure you'll get the data of the previous month:
		
SET CURRENT_MONTH_PATTERN = (Select CONCAT('.*date=',TO_VARCHAR(CURRENT_DATE() - 3 ,'YYYY-MM'),'.*'));

-- Commands used to populate the 3 tables created with the data coming from the Stages:


COPY INTO ETH.ETH_SCHEMA.CONTRACTS
FROM(
select
t.$1:address,
t.$1:block_hash,
t.$1:block_number,
t.$1:block_timestamp,
t.$1:bytecode,
t.$1:date,
t.$1:last_modified
from @ETH.ETH_SCHEMA.CONTRACTS_STAGE t
)
PATTERN = $CURRENT_MONTH_PATTERN;


COPY INTO ETH.ETH_SCHEMA.TOKEN_TRANSFERS
FROM (
select
t.$1:block_hash,
t.$1:block_number,
t.$1:block_timestamp,
t.$1:date,
t.$1:from_address,
t.$1:to_address,
t.$1:last_modified,
t.$1:log_index,
t.$1:token_address,
t.$1:transaction_hash,
t.$1:value

from @ETH.ETH_SCHEMA.TOKEN_TRANSFERS t
)
PATTERN = $CURRENT_MONTH_PATTERN;



COPY INTO ETH.ETH_SCHEMA.TRANSACTIONS
FROM (
select
t.$1:block_hash,
t.$1:block_number,
t.$1:block_timestamp,
t.$1:date,
t.$1:from_address,
t.$1:gas,
t.$1:gas_price,
t.$1:hash,
t.$1:input,
t.$1:last_modified,
t.$1:max_fee_per_gas,
t.$1:max_priority_fee_per_gas,
t.$1:nonce,
t.$1:receipt_contract_address,
t.$1:receipt_cumulative_gas_used,
t.$1:receipt_effective_gas_price,
t.$1:receipt_gas_used,
t.$1:receipt_status,
t.$1:to_address,
t.$1:transaction_index,
t.$1:transaction_type,
t.$1:value

from @ETH.ETH_SCHEMA.TRANSACTIONS t
)
PATTERN = $CURRENT_MONTH_PATTERN;


use role SYSADMIN;

create database DBT;

ALTER USER jeipe
SET RSA_PUBLIC_KEY='MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKXXXXXX';

SELECT count(*) from ETH.ETH_SCHEMA.CONTRACTS; 
--948804
DESCRIBE TABLE ETH.ETH_SCHEMA.CONTRACTS;
/**
name	type
ADDRESS	VARCHAR(16777216)
BLOCK_HASH	VARCHAR(16777216)
BLOCK_NUMBER	NUMBER(38,0)
BLOCK_TIMESTAMP	TIMESTAMP_NTZ(9)
BYTECODE	VARCHAR(16777216)
DATE	DATE
LAST_MODIFIED	TIMESTAMP_NTZ(9)
**/
SELECT distinct date from ETH.ETH_SCHEMA.CONTRACTS order by date desc;

select count(*) from ETH.ETH_SCHEMA.CONTRACTS where date>='2026-11-01' and date<='2026-11-02'; --299086
select count(*) from ETH.ETH_SCHEMA.TOKEN_TRANSFERS where date>='2026-11-01' and date<='2026-11-02'; --6648538
select count(*) from ETH.ETH_SCHEMA.TRANSACTIONS where date>='2026-11-01' and date<='2026-11-02'; --3545003

CREATE ROLE TESTER;
		
GRANT ROLE TESTER TO USER jeipe;

CREATE ROLE BA;
GRANT ROLE TESTER TO USER jeipe;

CREATE DATABSE SEEDS;
CREATE SCHEMA SEEDS.DBT_JEIPE_STATIC;
```



### Resources:
- Learn more about dbt [in the docs](https://docs.getdbt.com/docs/introduction)
- Check out [Discourse](https://discourse.getdbt.com/) for commonly asked questions and answers
- Join the [chat](https://community.getdbt.com/) on Slack for live discussions and support
- Find [dbt events](https://events.getdbt.com) near you
- Check out [the blog](https://blog.getdbt.com/) for the latest news on dbt's development and best practices
- Feel free to install [claude agent skills](https://github.com/dbt-labs/dbt-agent-skills)
