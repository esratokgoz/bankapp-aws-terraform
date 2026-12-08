#!/bin/bash
# ^ This file is BASH code. Run it with: bash scripts/create-state-bucket.sh

# WHAT THIS SCRIPT DOES:
# It creates the S3 bucket where Terraform keeps its "notebook" (the state file).
# Run it ONCE, before "terraform init".
# We make the bucket with a script, not with Terraform,
# so "terraform destroy" can never delete Terraform's own notebook.

# Safety switch: if any command fails, STOP the script at once.
set -euo pipefail


# ---------- STEP 1: VARIABLES (the "ingredients") ----------
# A variable is a box with a name. We write the value once and use the name everywhere.
# Rule: NO spaces around "=".

EXPECTED_ACCOUNT="965984382069"                        # my own AWS account number
BUCKET_NAME="esra-bankapp-tfstate-${EXPECTED_ACCOUNT}" # ${...} = put the value here -> esra-bankapp-tfstate-965984382069
AWS_REGION="eu-west-3"                                 # Paris
AWS_PROFILE="${AWS_PROFILE:-personal}"                 # use the "personal" login, if no other profile is chosen


# ---------- STEP 2: SAFETY CHECK - am I in MY account? ----------
# Ask AWS "which account am I in?" and keep the answer in the box ACCOUNT.
# $( ... ) = run this command and keep its answer.
ACCOUNT=$(aws sts get-caller-identity --profile "$AWS_PROFILE" --query Account --output text)

# echo = print a message on the screen
echo "Using profile $AWS_PROFILE, account $ACCOUNT"

# If the account is NOT (!=) my account -> print an error and stop (exit 1).
# This protects me from building in the team account by mistake.
if [ "$ACCOUNT" != "$EXPECTED_ACCOUNT" ]; then
  echo "ERROR: this is not account $EXPECTED_ACCOUNT. Stopping."
  exit 1
fi   # "fi" = end of the "if" (it is "if" backwards)


# ---------- STEP 3: CREATE THE BUCKET (only if it does not exist yet) ----------
# head-bucket asks AWS: "does this bucket exist?"
# >/dev/null 2>&1 = throw all of AWS's answer text into the rubbish bin; we only need yes/no.
if aws s3api head-bucket --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" >/dev/null 2>&1; then
  # YES, it exists -> do nothing
  echo "Bucket already exists, skipping creation."
else
  # NO -> create it in Paris
  # "\" at the end of a line = the command continues on the next line
  aws s3api create-bucket \
    --bucket "$BUCKET_NAME" \
    --region "$AWS_REGION" \
    --profile "$AWS_PROFILE" \
    --create-bucket-configuration LocationConstraint="$AWS_REGION"
  echo "Bucket created."
fi
# Because we check first, we can run this script many times with no errors ("idempotent").


# ---------- STEP 4: VERSIONING - keep old versions ----------
# Like "Version history" in Google Docs:
# if the state file breaks, we can go back to an older version.
aws s3api put-bucket-versioning \
  --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" \
  --versioning-configuration Status=Enabled
echo "Versioning on."


# ---------- STEP 5: ENCRYPTION - lock the files ----------
# The state file can contain secrets (passwords, keys), so we lock it.
# AES256 = a strong lock; AWS keeps the key for us, and it is free.
# The part inside '{ ... }' is JSON = settings in a format AWS understands.
aws s3api put-bucket-encryption \
  --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": { "SSEAlgorithm": "AES256" },
      "BucketKeyEnabled": true
    }]
  }'
echo "Encryption on."


# ---------- STEP 6: BLOCK PUBLIC ACCESS - nobody on the internet can see it ----------
# 4 settings, all "true" = close every door to the public.
aws s3api put-public-access-block \
  --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
echo "Public access blocked."


# ---------- STEP 7: HTTPS ONLY - no unsafe connections ----------
# A bucket policy = the rules of the bucket.
# This rule says: DENY everything (s3:*) for everyone (*)
# IF the connection is NOT secure (SecureTransport = false), so only HTTPS is allowed.
# \" = a quote INSIDE the text (we need it because the whole policy is inside "...").
aws s3api put-bucket-policy \
  --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" \
  --policy "{
    \"Version\": \"2012-10-17\",
    \"Statement\": [{
      \"Sid\": \"DenyInsecureTransport\",
      \"Effect\": \"Deny\",
      \"Principal\": \"*\",
      \"Action\": \"s3:*\",
      \"Resource\": [\"arn:aws:s3:::$BUCKET_NAME\", \"arn:aws:s3:::$BUCKET_NAME/*\"],
      \"Condition\": { \"Bool\": { \"aws:SecureTransport\": \"false\" } }
    }]
  }"
echo "HTTPS only."


# ---------- STEP 8: TAGS - labels to find the bucket easily ----------
# Tags are like name stickers: Key = the label, Value = what it says.
aws s3api put-bucket-tagging \
  --bucket "$BUCKET_NAME" --profile "$AWS_PROFILE" \
  --tagging 'TagSet=[{Key=Name,Value=esra-bankapp-terraform-state},{Key=Project,Value=bankapp}]'
echo "Tags added."


echo "Done. State bucket $BUCKET_NAME is ready."
