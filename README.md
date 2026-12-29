# terraform-hands-on: AWS × Terraform ハンズオン学習プロジェクト

Terraform を使って AWS 上にインフラストラクチャを構築しながら、IaC の基礎、Module の再利用、State 管理、環境分離を段階的に学ぶリポジトリです。

**目標:**
1. 機能・責務ごとに Terraform ファイルを分ける
2. 再利用可能な Module を作成する
3. `dev`、`stg`、`prod` 環境で構成を再利用する

## クイックスタート

### 環境要件

- Terraform >= 1.0.0
- AWS CLI（`terraform` Profile 設定済み）
- Python 3.8+（オプション：スクリプト実行時）

### セットアップ

```powershell
# AWS CLI Profile の確認
aws sts get-caller-identity --profile terraform

# リポジトリをクローン（またはダウンロード）
cd terraform-hands-on
```

## ディレクトリ構成

```
terraform-hands-on/
├── .kiro/                          # Kiro IDE 設定
│   └── steering/
│       └── terraform-hands-on-steering.md
├── .gitignore                      # Git 無視ファイル設定
├── README.md                       # このファイル
├── labs/                           # 「お題」ごとの独立ハンズオン
│   └── basics/dev/                 # Phase 1: 基本構成
│       ├── main.tf
│       ├── provider.tf
│       ├── versions.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── network.tf
│       ├── storage.tf
│       ├── terraform.tfvars.example
│       └── README.md
└── modules/                        # Phase 2 以降：再利用 Module
    ├── network/
    ├── security/
    └── storage/
```

## 学習ロードマップ

### Phase 1: ファイル分割と基本構成（現在）

**目標:** Terraform ファイルの役割を理解し、最小構成のインフラを構築

**対象:** `labs/basics/dev/`

**リソース:**
- VPC + Subnet + Internet Gateway
- S3 バケット（非公開構成）

**学習内容:**
- `versions.tf`、`provider.tf`、`variables.tf`、`outputs.tf`、`main.tf` の役割
- 同じディレクトリ内のファイル分割の効果
- `terraform fmt`、`validate`、`plan`、`apply`、`destroy` の使い分け
- State ファイルの概念

**所要時間:** 1-2 時間

**実行:**
```powershell
cd labs/basics/dev
terraform init
terraform plan
# 明示的な指示後
# terraform apply
# terraform destroy
```

詳細は [labs/basics/dev/README.md](./labs/basics/dev/README.md) を参照。

---

### Phase 2: 共通 Module 化と環境再利用（準備中）

**目標:** ネットワークとストレージを Module として切り出し、異なる環境から再利用

**対象:** `modules/`、`labs/ec2/dev/`、`labs/ec2/stg/`

**リソース:**
- Module: network（VPC、Subnet、Route Table）
- Module: storage（S3 設定）
- Root Module: EC2 ハンズオン（Module を呼び出して環境を構築）

**学習内容:**
- Module の構造と入力・出力設計
- 複数環境での再利用パターン
- `terraform.tfvars` による環境分離
- Module 間の依存関係

**所要時間:** 2-3 時間

---

### Phase 3: パターン別ハンズオン（準備中）

各リソースタイプの ハンズオンを準備。各ラボは Phase 2 の Module を再利用：

1. **EC2 ハンズオン** (`labs/ec2/`)
   - VPC + Subnet + Security Group + EC2
   - 基本ネットワークとインスタンス管理

2. **ECS ハンズオン** (`labs/ecs/`)
   - VPC + ECS + 必要に応じて ALB、IAM
   - コンテナ実行形態

3. **RDS ハンズオン** (`labs/rds/`)
   - VPC + RDS（マルチ AZ は既定では無効）
   - データベース管理と課金リスク

4. **EKS ハンズオン** (`labs/eks/`)
   - VPC + EKS（高コスト注意）
   - 構成ファイルの提供のみ（本番実装は明示的な指示後）

---

### Phase 4: State と運用（準備中）

- S3 Remote Backend による State 管理
- State Lock（DynamoDB）による競合制御
- State 分離戦略（ネットワーク × アプリケーション）
- CI Pipeline による自動検証（`terraform fmt`、`validate`）

---

## 環境変数と認証

### AWS Profile 設定

```powershell
# Profile が設定済みか確認
aws sts get-caller-identity --profile terraform

# 出力例：
# {
#     "UserId": "AIDAIOSFODNN7EXAMPLE",
#     "Account": "123456789012",
#     "Arn": "arn:aws:iam::123456789012:user/terraform"
# }
```

### 認証問題の切り分け

`AWS_SECRET_ACCESS_KEY` 環境変数とプロファイルが競合する場合、エラーが発生します。

```powershell
# 環境変数を確認
$env:AWS_ACCESS_KEY_ID
$env:AWS_SECRET_ACCESS_KEY
$env:AWS_SESSION_TOKEN

# 競合する場合は削除
$env:AWS_ACCESS_KEY_ID = $null
$env:AWS_SECRET_ACCESS_KEY = $null
$env:AWS_SESSION_TOKEN = $null
```

## 共通設定

### デフォルト値

- **リージョン:** `ap-northeast-1`（東京）
- **環境:** `dev`
- **Profile:** `terraform`
- **共通タグ:**
  ```hcl
  ManagedBy = "Terraform"
  Project   = "terraform-hands-on"
  Environment = "dev" (環境ごとに上書き)
  ```

### タグの確認

AWS Console または CLI で、すべてのリソースに共通タグが付与されていることを確認：

```powershell
aws ec2 describe-tags --profile terraform --filters "Name=key,Values=ManagedBy" --region ap-northeast-1
```

## ベストプラクティス

### 安全性

- ✓ State ファイルは `.gitignore` に登録（`.tfvars` も同様）
- ✓ 機密情報（API キー、パスワード）をコードに埋め込まない
- ✓ IAM は最小権限の原則
- ✓ Public Access は必要性を明示的に検討

### 可読性・保守性

- ✓ ファイルを機能ごとに分割（`network.tf`、`storage.tf` など）
- ✓ `variables.tf` に `type` と `description` を記載
- ✓ `outputs.tf` に使用方法を記載
- ✓ 複雑な Module は README を追加

### 運用

- ✓ 各ハンズオンで `terraform plan` の出力を確認
- ✓ 学習後は必ず `terraform destroy` でリソース削除
- ✓ State は バージョン管理対象外（ただし `.terraform.lock.hcl` は対象）

## よくある質問

### Q: 同じディレクトリのファイルを分けても State は分離されない？

**A:** はい。同じディレクトリにある `.tf` ファイルはすべて同じ State で管理されます。State を分けたい場合は、異なるディレクトリまたは Module として分割してください。

### Q: Module と State の分割はいつ必要？

**A:** 以下の場合を検討：
- 複数チームで管理範囲を分けたい
- 更新頻度が大きく異なるリソースがある（ネットワーク × アプリケーション）
- リソース削除のリスクを分離したい

ただし、複雑さが増すため、最初は単一 State で開始することを推奨。

### Q: S3 Remote Backend はいつ導入する？

**A:** チーム開発やインフラが成熟してから。Phase 4 で詳細を解説。

### Q: 本番環境 (`prod`) はいつ構築する？

**A:** 設計例として示しますが、実装依頼まで作成しません。Phase 2 で環境分離の仕組みを学習後、同じパターンで展開可能。

## トラブルシューティング

### エラー: "Profile not found"

```powershell
# Profile が存在するか確認
aws configure list --profile terraform

# 存在しない場合は設定
aws configure --profile terraform
```

### エラー: "InvalidAction"

AWS CLI のアクセスキーに不十分な権限がある。IAM ユーザーに以下の権限を付与：
- `ec2:*`（開発環境向けの簡略版）
- `s3:*`

本番環境ではより限定的なポリシーを使用。

### エラー: "terraform.tfstate already exists"

ディレクトリにすでに State ファイルが存在。以下いずれかの対応：
- 既存 State を継続利用：`terraform plan` で確認
- State をリセット：`rm terraform.tfstate*` → `terraform init`（リソースは AWS に残る）

## 参考資料

- [HashiCorp Terraform 公式ドキュメント](https://developer.hashicorp.com/terraform)
- [AWS Terraform Provider](https://registry.terraform.io/providers/hashicorp/aws/latest)
- [Terraform Best Practices](https://docs.aws.amazon.com/prescriptive-guidance/latest/terraform-aws-provider-best-practices/)
- [Steering Rules](./kiro/steering/terraform-hands-on-steering.md)

## ライセンス

このプロジェクトは学習目的で公開されています。

---

**最後に:** 段階的に実装を進め、各フェーズで十分に理解してから次へ進むことをお勧めします。質問や改善提案は Issue でお知らせください。
