# Terraform ハンズオン Phase 1: 基本構成

## 概要

このラボは、Terraform の基本的なファイル構成とコマンドを学ぶための最小構成です。

**作成されるリソース：**
- VPC（10.0.0.0/16）
- パブリックサブネット（10.0.1.0/24）
- インターネットゲートウェイ
- ルートテーブル
- S3 バケット（非公開、暗号化有効）

## ファイル構成と役割

```
.
├── versions.tf         # Terraform と Provider のバージョン要件
├── provider.tf         # AWS Provider の設定（認証、リージョン、共通タグ）
├── variables.tf        # 入力変数の定義
├── outputs.tf          # 出力値の定義
├── main.tf             # Module 呼び出しと主要な構成の入口
├── network.tf          # VPC、Subnet、IGW などネットワークリソース
├── storage.tf          # S3 バケットなどストレージリソース
├── terraform.tfvars.example  # 変数の値の例（.gitignore に登録済み）
└── README.md           # このファイル
```

### ファイルの役割

| ファイル | 役割 | 説明 |
|---------|------|------|
| `versions.tf` | バージョン管理 | 必要な Terraform と Provider のバージョン要件を記載 |
| `provider.tf` | Provider 設定 | AWS 認証情報、リージョン、共通タグを指定 |
| `variables.tf` | 入力変数 | リソースをカスタマイズするための変数を定義 |
| `outputs.tf` | 出力値 | `terraform apply` 後に表示する値を定義 |
| `main.tf` | 入口 | Module 呼び出しと全体構成の説明を記載 |
| `network.tf` | ネットワーク | VPC、Subnet、Route Table などを定義 |
| `storage.tf` | ストレージ | S3 バケットを定義 |

**重要:** 同じディレクトリ内の複数 `.tf` ファイルは、同じ Terraform State と同じ `terraform apply` で管理されます。ファイルを分けても State は分離されません。State を分けたい場合は、Phase 2 で Module や別ディレクトリに分割します。

## 前提条件

1. **Terraform がインストール済み**
   ```powershell
   terraform version
   ```

2. **AWS CLI が設定済み（`terraform` Profile）**
   ```powershell
   aws sts get-caller-identity --profile terraform
   ```

3. **環境変数の確認**
   - `AWS_SECRET_ACCESS_KEY` や `AWS_ACCESS_KEY_ID` が設定されている場合、Profile の値と競合する可能性があります。
   - 以下のコマンドで確認：
     ```powershell
     $env:AWS_ACCESS_KEY_ID
     $env:AWS_SECRET_ACCESS_KEY
     ```
   - 競合する場合は、環境変数を削除してから実行してください。

## 実行手順

### 1. 変数ファイルを準備

```powershell
cd labs/basics/dev
Copy-Item terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` を編集し、`s3_bucket_name` を**グローバルに一意な値**に変更：
```
s3_bucket_name = "terraform-hands-on-20240101-dev"
```

### 2. Terraform を初期化

```powershell
terraform init
```

**出力例：**
```
Initializing the backend...
Initializing provider plugins...
Terraform has been successfully configured!
```

**初期化後の確認：**
- `.terraform/` ディレクトリが作成される
- `.terraform.lock.hcl` ファイルが作成される

### 3. 構文と構成を検証

```powershell
terraform fmt -check
terraform validate
```

**出力例：**
```
Success! The configuration is valid.
```

### 4. 計画を確認（AWS リソースは作成されません）

```powershell
terraform plan -out=tfplan
```

**出力例：**
```
Terraform will perform the following actions:

  # aws_internet_gateway.main will be created
  + resource "aws_internet_gateway" "main" {
      + arn = (known after apply)
      + id  = (known after apply)
      + tags = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-igw"
          + "Project"     = "terraform-hands-on"
        }
      + vpc_id = (known after apply)
    }

  # aws_route_table.public will be created
  + resource "aws_route_table" "public" {
  ...
```

**ここで着目する点：**
- `# リソース名 will be created` → 作成予定のリソース
- `+ resource_type.name` → 追加されるリソース
- `(known after apply)` → 作成後に決定される値（ID など）

### 5. AWS リソースの作成（明示的な指示があった場合のみ）

```powershell
terraform apply tfplan
```

## 出力値の確認

`apply` 後、以下のコマンドで作成されたリソースの情報を確認：

```powershell
terraform output
```

**出力例：**
```
internet_gateway_id = "igw-0123456789abcdef0"
public_subnet_cidr = "10.0.1.0/24"
public_subnet_id = "subnet-0123456789abcdef0"
s3_bucket_arn = "arn:aws:s3:::terraform-hands-on-20240101-dev"
s3_bucket_id = "terraform-hands-on-20240101-dev"
s3_bucket_region = "ap-northeast-1"
vpc_cidr = "10.0.0.0/16"
vpc_id = "vpc-0123456789abcdef0"
```

特定の出力値だけを取得：
```powershell
terraform output vpc_id
terraform output s3_bucket_arn
```

## State ファイルについて

- `terraform.tfstate`: 現在の AWS リソースの状態を記録
- `terraform.tfstate.backup`: 前回の実行時の State バックアップ
- **重要:** これらのファイルには機密情報が含まれるため、**Git に登録しないこと**（`.gitignore` に登録済み）

ローカル開発時は `terraform.tfstate` で十分ですが、チーム開発では S3 Remote Backend を使用します。

## 削除手順（リソース削除と課金停止）

```powershell
terraform destroy
```

**確認プロンプト：**
```
Do you really want to destroy all resources?
Terraform will destroy all your managed infrastructure.
Responses: yes, no
```

`yes` を入力して削除を実行。

**削除されるもの：**
- VPC、Subnet、IGW、Route Table
- S3 バケット（バージョニングが有効な場合、削除前にバージョン情報をクリアする必要があります）

## 想定費用（2024年時点）

- **VPC**: 無料（AWS 無料利用枠）
- **Subnet**: 無料
- **S3 バケット**: 月額数 USD（ストレージサイズに依存）
- **1ヶ月運用の場合**: ~1 USD（S3 のみ）

**コスト削減のポイント：**
- 学習後は必ず `terraform destroy` を実行してリソースを削除
- S3 バージョニングは学習初期段階では有効にしない

## よくあるエラー

### エラー 1: 認証エラー

```
Error: error configuring Terraform AWS Provider: no valid credential sources for Terraform AWS Provider found.
```

**原因:** Profile が見つからない、環境変数とプロファイルが競合している。

**対策：**
```powershell
# 環境変数を確認・削除
$env:AWS_ACCESS_KEY_ID = $null
$env:AWS_SECRET_ACCESS_KEY = $null

# Profile が存在するか確認
aws sts get-caller-identity --profile terraform
```

### エラー 2: S3 バケット名が既に存在

```
Error: Error creating S3 bucket: BucketAlreadyExists: The requested bucket name is not available.
```

**原因:** S3 バケット名がグローバルに一意でない。

**対策:** `terraform.tfvars` の `s3_bucket_name` をより一意な名前に変更：
```
s3_bucket_name = "terraform-hands-on-$(Get-Random)-dev"
```

### エラー 3: Provider のバージョンが古い

```
Error: Unsupported resource type
```

**原因:** AWS Provider が古く、新しいリソースに未対応。

**対策:**
```powershell
terraform init -upgrade
```

## 次の学習ステップ（Phase 2）

### Phase 2 での Module 化

現在の構成を、以下のように Module 化する予定：

```
modules/
├── network/
│   ├── main.tf         # VPC、Subnet、IGW の定義
│   ├── variables.tf
│   ├── outputs.tf
│   └── README.md
└── storage/
    ├── main.tf         # S3 バケットの定義
    ├── variables.tf
    └── outputs.tf
```

**Module 化のメリット：**
- VPC 構成を `dev`、`stg`、`prod` で再利用可能に
- ネットワークとストレージを独立して管理可能に
- State の分離も可能（将来）

### Phase 2 での実装例

現在の `network.tf` を `modules/network/` に移動し、以下のように呼び出す：

```hcl
module "network" {
  source = "../../../modules/network"

  vpc_cidr              = var.vpc_cidr
  environment           = var.environment
  enable_dns_hostnames  = var.enable_dns_hostnames
  subnet_cidr           = var.subnet_cidr
}
```

## 参考リンク

- [Terraform Files and Configuration Structure](https://developer.hashicorp.com/terraform/language/files)
- [AWS Terraform Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform State](https://developer.hashicorp.com/terraform/language/state)
- [Creating Modules](https://developer.hashicorp.com/terraform/language/modules/develop)
