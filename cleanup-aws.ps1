# Activate virtual environment if needed
# .\venv\Scripts\activate

Write-Host "=== AWS Cleanup Script Started ==="

# -----------------------------
# 1. Delete all S3 buckets
# -----------------------------
Write-Host "`nDeleting all S3 buckets..."
$s3Buckets = aws s3 ls | ForEach-Object { ($_ -split " ")[-1] }
foreach ($bucket in $s3Buckets) {
    Write-Host "Deleting bucket: $bucket"
    aws s3 rb "s3://$bucket" --force
}

# -----------------------------
# 2. Terminate all EC2 instances
# -----------------------------
Write-Host "`nTerminating all EC2 instances..."
$instances = aws ec2 describe-instances --query 'Reservations[*].Instances[*].InstanceId' --output text
if ($instances) {
    aws ec2 terminate-instances --instance-ids $instances
} else {
    Write-Host "No EC2 instances found."
}

# -----------------------------
# 3. Delete unattached EBS volumes
# -----------------------------
Write-Host "`nDeleting unattached EBS volumes..."
$volumes = aws ec2 describe-volumes --filters Name=status,Values=available --query 'Volumes[*].VolumeId' --output text
foreach ($vol in $volumes) {
    Write-Host "Deleting volume: $vol"
    aws ec2 delete-volume --volume-id $vol
}

# -----------------------------
# 4. Release unassigned Elastic IPs
# -----------------------------
Write-Host "`nReleasing unassigned Elastic IPs..."
$eips = aws ec2 describe-addresses --query 'Addresses[?AssociationId==null].AllocationId' --output text
foreach ($eip in $eips) {
    Write-Host "Releasing Elastic IP: $eip"
    aws ec2 release-address --allocation-id $eip
}

# -----------------------------
# 5. Delete all RDS instances
# -----------------------------
Write-Host "`nDeleting all RDS instances..."
$rdsInstances = aws rds describe-db-instances --query 'DBInstances[*].DBInstanceIdentifier' --output text
foreach ($rds in $rdsInstances) {
    Write-Host "Deleting RDS instance: $rds"
    aws rds delete-db-instance --db-instance-identifier $rds --skip-final-snapshot
}

# -----------------------------
# 6. Delete all DynamoDB tables
# -----------------------------
Write-Host "`nDeleting all DynamoDB tables..."
$tables = aws dynamodb list-tables --query 'TableNames[*]' --output text
foreach ($table in $tables) {
    Write-Host "Deleting table: $table"
    aws dynamodb delete-table --table-name $table
}

Write-Host "`n=== AWS Cleanup Script Completed ==="
