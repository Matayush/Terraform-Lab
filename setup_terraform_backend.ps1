# -------------------------------
# Terraform Azure Backend Setup
# -------------------------------

# Variables
$RESOURCE_GROUP_NAME = "terraRG"
$LOCATION = "eastus"
$STORAGE_ACCOUNT_NAME = "tfstate6jsjd"
$CONTAINER_NAME = "tfstate"
$KEYVAULT_NAME = "myKeyVault-mateusz"  # Make it unique
$SECRET_NAME = "terraform-backend-key"

# Check Az module
if (-not (Get-Module -ListAvailable -Name Az)) {
    Write-Host "Installing Az module..."
    Install-Module -Name Az -Scope CurrentUser -Repository PSGallery -Force -AllowClobber
}

Import-Module Az

# Login to Azure
Write-Host "Logging in to Azure..."
Connect-AzAccount

# Ensure Resource Group exists
if (-not (Get-AzResourceGroup -Name $RESOURCE_GROUP_NAME -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Resource Group..."
    New-AzResourceGroup -Name $RESOURCE_GROUP_NAME -Location $LOCATION
}

# Ensure Storage Account exists
if (-not (Get-AzStorageAccount -ResourceGroupName $RESOURCE_GROUP_NAME -Name $STORAGE_ACCOUNT_NAME -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Storage Account..."
    New-AzStorageAccount -ResourceGroupName $RESOURCE_GROUP_NAME `
        -Name $STORAGE_ACCOUNT_NAME `
        -Location $LOCATION `
        -SkuName Standard_LRS `
        -Kind StorageV2
}

# Get Storage Account context
$storageContext = (Get-AzStorageAccount -ResourceGroupName $RESOURCE_GROUP_NAME -Name $STORAGE_ACCOUNT_NAME).Context

# Ensure Blob Container exists
if (-not (Get-AzStorageContainer -Name $CONTAINER_NAME -Context $storageContext -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Blob Container..."
    New-AzStorageContainer -Name $CONTAINER_NAME -Context $storageContext
}

# Ensure Key Vault exists
if (-not (Get-AzKeyVault -VaultName $KEYVAULT_NAME -ResourceGroupName $RESOURCE_GROUP_NAME -ErrorAction SilentlyContinue)) {
    Write-Host "Creating Key Vault..."
    New-AzKeyVault -Name $KEYVAULT_NAME -ResourceGroupName $RESOURCE_GROUP_NAME -Location $LOCATION
}

# Add current user to Key Vault access policy
$currentUser = Get-AzADSignedInUser
Set-AzKeyVaultAccessPolicy -VaultName $KEYVAULT_NAME -ObjectId $currentUser.Id -PermissionsToSecrets get,set,list

# Retrieve Storage Account key
$ACCOUNT_KEY = (Get-AzStorageAccountKey -ResourceGroupName $RESOURCE_GROUP_NAME -Name $STORAGE_ACCOUNT_NAME)[0].Value

# Store key in Key Vault
Write-Host "Storing Storage Account key in Key Vault..."
Set-AzKeyVaultSecret -VaultName $KEYVAULT_NAME -Name $SECRET_NAME -SecretValue (ConvertTo-SecureString $ACCOUNT_KEY -AsPlainText -Force)

# Retrieve key from Key Vault
Write-Host "Retrieving key from Key Vault..."
$ACCOUNT_KEY_FROM_VAULT = (Get-AzKeyVaultSecret -VaultName $KEYVAULT_NAME -Name $SECRET_NAME).SecretValueText

# Set environment variable for Terraform
Write-Host "Setting ARM_ACCESS_KEY environment variable..."
$env:ARM_ACCESS_KEY = $ACCOUNT_KEY_FROM_VAULT

# Verify
Write-Host "ARM_ACCESS_KEY set successfully."

# Run Terraform init
Write-Host "Initializing Terraform..."
terraform init -reconfigure
