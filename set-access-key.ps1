
# Define Resource Group and Storage Account names
$RESOURCE_GROUP_NAME = "terraRG"
$STORAGE_ACCOUNT_NAME = "tfstate6jsjd"

# Retrieve the Storage Account key
$ACCOUNT_KEY = (Get-AzStorageAccountKey -ResourceGroupName $RESOURCE_GROUP_NAME -Name $STORAGE_ACCOUNT_NAME)[0].Value

# Set the environment variable for Terraform
$env:ARM_ACCESS_KEY = $ACCOUNT_KEY
