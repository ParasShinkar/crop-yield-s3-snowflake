-- 02_storage_integration.sql
-- A storage integration lets Snowflake read S3 by assuming an IAM role,
-- so no AWS access keys are stored in Snowflake or in this repo.
--
-- Before running: create the IAM role (e.g. powerbi.role) in AWS and attach
-- aws/s3-access-policy.json to it. Replace <AWS_ACCOUNT_ID> below.
USE ROLE ACCOUNTADMIN;

-- IF NOT EXISTS (not CREATE OR REPLACE): replacing an integration generates a
-- NEW external ID, which silently breaks the AWS trust policy.
CREATE STORAGE INTEGRATION IF NOT EXISTS PBI_Integration
  TYPE                      = EXTERNAL_STAGE
  STORAGE_PROVIDER          = 'S3'
  ENABLED                   = TRUE
  STORAGE_AWS_ROLE_ARN      = 'arn:aws:iam::<AWS_ACCOUNT_ID>:role/powerbi.role'
  STORAGE_ALLOWED_LOCATIONS = ('s3://powerbi.project/');

-- Copy STORAGE_AWS_IAM_USER_ARN and STORAGE_AWS_EXTERNAL_ID from this output
-- into aws/trust-policy.template.json, then paste that JSON into
-- AWS IAM > Roles > powerbi.role > Trust relationships > Edit trust policy.
DESC INTEGRATION PBI_Integration;
