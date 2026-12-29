# Terraform EKS handson

AWSインフラとEKS add-onはTerraformの独立したroot moduleとして管理します。AWS側でEKS Auto Modeを有効にし、Kubernetes側では`metrics-server` add-onを管理します。どちらのroot moduleもS3 backendを使用するため、Terraformを実行するIAM identityには対象バケットへの読み書き権限が必要です。

## 事前準備

- Terraform 1.10以上、AWS CLI v2、TFLint、tfsecをローカルPCにインストールします。
- `aws/main.tf`と`kubernetes/main.tf`に設定したS3バケットが存在し、両state keyへの読み書き権限があることを確認します。現在stateロックは無効です（`use_lockfile = false`）。同じstateに対する同時実行は避けてください。
- AWS IAM identityに必要なAWSリソース操作権限と`iam:PassRole`があることを確認します。AWS Administrator権限であっても、EKS Kubernetes API上の権限は別途必要です。
- `aws/terraform.tfvars`の`shared_iam_role_arn`にはEKSにアクセスさせるIAM principal ARNを設定します。現在の変数説明はIAM role ARNですが、設定例の値がIAM user ARNの場合は説明と値を揃えてください。
- `aws/terraform.tfvars.example`のownerやCIDRは例の値です。実環境に合わせて設定します。機密情報や実環境用tfvarsをGitにコミットしないでください。

## AWS認証情報の確認・設定（PowerShell）

現在の認証identityと既定リージョンを確認します。

```powershell
aws sts get-caller-identity
aws configure list
```

IAM userのアクセスキーを使用する場合、プロファイルを作成または再設定してから、そのプロファイルを選択します。アクセスキーとシークレットキーは対話入力し、ソースコードやREADMEに記載しないでください。

```powershell
aws configure --profile eks-handson
$env:AWS_PROFILE = "eks-handson"
$env:AWS_DEFAULT_REGION = "ap-northeast-1"
aws sts get-caller-identity
```

AWS IAM Identity Center (SSO) を使用する場合は、次の方法でログインします。

```powershell
aws configure sso --profile eks-handson
aws sso login --profile eks-handson
$env:AWS_PROFILE = "eks-handson"
aws sts get-caller-identity
```

`get-caller-identity`の結果が想定したAWSアカウントとIAM user/roleであることを確認してからTerraformを実行します。認証を切り替えるときは`$env:AWS_PROFILE`を変更し、再度確認してください。

## CIチェック

Terraform設定とprovider lock fileは`aws/`と`kubernetes/`それぞれ独立しています。変更したroot moduleごとに以下を実行してください。以下はAWS認証とS3 backendへのアクセスができる環境で実行します。

```powershell
# 例: AWS root module
Set-Location .\aws
terraform fmt -check -recursive
terraform init -input=false
terraform validate
tflint --init
tflint
tfsec .
```

`kubernetes/`側を検証する場合は`aws`を`kubernetes`に置き換えて同じ順序で実行します。Kubernetes側のplanは対象EKSクラスターが既に存在し、実行identityがクラスターにアクセスできる状態で実施してください。CIではファイルを書き換える`terraform fmt`ではなく、書式違反を検出する`terraform fmt -check`を使用します。

## Terraformリソース作成

まずAWSリソースを作成します。

```powershell
Set-Location .\aws
terraform init
terraform plan -out=tfplan
terraform apply
```

AWS側のplanで意図しない変更がないことを確認してからapplyします。作成されたクラスターにローカルから接続するには、出力されたクラスター名を使います。

```powershell
aws eks update-kubeconfig --region ap-northeast-1 --name $clusterName
kubectl get nodes
```

次にEKS add-onを管理します。

```powershell
Set-Location ..\kubernetes
terraform init
terraform plan
terraform apply
```

## Terraformリソース削除

Terraformのroot moduleはstateが別々です。依存関係に従い、先にKubernetes側（現在はEKS add-on）を削除し、その後AWS側のEKSおよび関連リソースを削除します。

```powershell
Set-Location .\kubernetes
terraform init
terraform plan -destroy
terraform destroy

Set-Location ..\aws
terraform init
terraform plan -destroy
terraform destroy
```

各destroy planの対象を確認してから実行してください。VPCのNAT Gateway、EKS Auto Mode、ログ等には料金が発生します。Terraform stateを保持するS3バケットはこの構成の削除対象ではありません。

## 適用前に確認するコード上の注意点

- `aws/eks.tf`では`bootstrap_cluster_creator_admin_permissions = false`です。EKSのAccess Entryは設定したIAM principalに作成されますが、`aws_eks_access_policy_association.shared_role_admin`の`count`条件がAccess Entryと逆になっています。そのため、値を設定しても管理者ポリシーが関連付かず、Kubernetes APIへアクセスできない可能性があります。apply前にAccess Entryとポリシー関連付けの条件および実際に使うARNを確認してください。AWS側のAdministrator権限だけではこのKubernetes権限の問題は解決しません。
- `aws/terraform.tfvars.example`には`cluster_endpoint_public_access_cidrs`がありますが、対応する変数とEKS設定が見当たりません。EKS API endpointの公開設定・許可CIDRを確認し、必要ならコードを修正してからapplyしてください。
- `kubernetes/terraform.tfvars.example`の`cluster_name`は現状のKubernetes root moduleで参照されていません。クラスター名は`kubernetes/main.tf`内でexecutor nameとsuffixから構成されています。
- READMEの手順では`terraform fmt -check`を使います。`terraform fmt -recursive`を直接実行するとファイルが変更されるため、変更を意図しないCIでは`-check`を付けてください。
