# クイックスタートガイド

AWS Lambda + Terraform の最小構成プロジェクトです。

## 📁 プロジェクト構成

```
lambda/
├── README.md              # 英語ドキュメント（詳細）
├── DEPLOYMENT.md          # デプロイガイド（詳細）
├── QUICKSTART.ja.md       # このファイル
├── .gitignore             # Git除外設定
├── Makefile               # 便利コマンド集
├── deploy.sh              # 自動デプロイスクリプト
├── src/
│   └── lambda_function.py # Lambda関数（Python 3.12）
└── terraform/
    ├── main.tf            # メインTerraform設定
    ├── variables.tf       # 変数定義
    ├── outputs.tf         # 出力定義
    └── terraform.tfvars.example  # 変数サンプル
```

## 🚀 デプロイ方法（3つの選択肢）

### 方法1: 自動スクリプト（最も簡単）

```bash
chmod +x deploy.sh
./deploy.sh
```

### 方法2: Makefile（推奨）

```bash
# すべてのコマンドを表示
make help

# フルデプロイ
make deploy

# テスト
make test

# ログ確認
make logs

# 削除
make destroy
```

### 方法3: 手動（学習用）

```bash
# 1. AWS認証確認
aws sts get-caller-identity

# 2. Terraform初期化
cd terraform
terraform init

# 3. プラン確認
terraform plan

# 4. デプロイ
terraform apply

# 5. テスト
aws lambda invoke \
  --function-name hello-world-lambda \
  --region us-east-1 \
  response.json

cat response.json
```

## ⚙️ カスタマイズ

### リージョン変更

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` を編集:
```hcl
aws_region = "ap-northeast-1"  # 東京リージョン
```

### Lambda設定変更

`terraform.tfvars` に追加:
```hcl
function_name      = "my-lambda"
timeout            = 60
memory_size        = 256
log_retention_days = 14
```

## 🔍 確認コマンド

```bash
# Lambda一覧
aws lambda list-functions --region us-east-1

# ログ確認
aws logs tail /aws/lambda/hello-world-lambda --follow

# Lambda詳細
aws lambda get-function --function-name hello-world-lambda
```

## 🧹 クリーンアップ

```bash
# リソース削除
make destroy

# または
cd terraform
terraform destroy

# 一時ファイル削除
make clean
```

## 📊 Phase 0 で想定したリスクへの対応

| リスク | 対応状況 |
|--------|----------|
| AWS認証/権限不足 | ✅ デプロイ前に `aws sts get-caller-identity` で確認 |
| ランタイム/ハンドラ名ミス | ✅ `lambda_function.lambda_handler` で固定 |
| ZIPパス構造ミス | ✅ Terraform `archive_file` で自動生成 |
| CloudWatch Logs権限不足 | ✅ `AWSLambdaBasicExecutionRole` を自動アタッチ |
| Windows環境でZIP破損 | ✅ Terraform provider でクロスプラットフォーム対応 |

## 📝 次のステップ

- [ ] API Gateway追加（HTTP endpoint）
- [ ] Remote State設定（S3 + DynamoDB）
- [ ] CI/CD パイプライン（GitHub Actions等）
- [ ] 環境別設定（dev/staging/prod）
- [ ] モニタリング・アラート設定

## 💡 便利なコマンド

```bash
# Terraform状態確認
cd terraform && terraform show

# 出力値確認
cd terraform && terraform output

# Lambda関数更新（コード変更後）
make apply

# フォーマット
make fmt
```

## 🆘 トラブルシューティング

### AWS認証エラー

```bash
aws configure
# または
export AWS_PROFILE=your-profile
```

### Terraform初期化エラー

```bash
make clean
make init
```

### Lambda実行エラー

```bash
# ログで詳細確認
make logs
```

## 📚 ドキュメント

- `README.md` - 英語版詳細ドキュメント
- `DEPLOYMENT.md` - デプロイ手順詳細
- Phase 0 前提条件はすべて満たしています ✅
