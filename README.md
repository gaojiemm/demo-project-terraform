# Demo Project Terraform

この Terraform プロジェクトは、GKE クラスタの構築と Helm による Argo CD のインストールを行います。

## デプロイフロー

このプロジェクトでは、基盤、アプリケーション、GitOps マニフェストを次の 3 つのリポジトリで管理します。

1. [`demo-project-terraform`](https://github.com/gaojiemm/demo-project-terraform)
   - Terraform で GKE クラスタを作成
   - Helm で Argo CD をインストール
2. [`demo-app`](https://github.com/gaojiemm/demo-app)
   - アプリケーションのコードを管理
   - Docker イメージをビルドしてコンテナレジストリへ push
3. [`gke-demo-manifests`](https://github.com/gaojiemm/gke-demo-manifests)
   - Kubernetes マニフェストを管理
   - 新しいコンテナイメージタグへ更新
   - Argo CD による GKE への自動同期を実行

```text
demo-project-terraform
    Terraform → GKE を作成 + Argo CD をインストール
                              ↓
demo-app
    アプリケーションをビルド → Docker イメージを push
                                      ↓
gke-demo-manifests
    イメージタグを更新 → Argo CD が自動同期
                                      ↓
                                     GKE
```

GitHub Actions のワークフローは各リポジトリに配置し、専用のパイプラインリポジトリは使用しません。

### GitOps によるアプリケーションのデプロイ

- アプリケーションのリリースは `demo-app` の **Demo App CI/CD** から開始します。
- アプリケーションの Kubernetes マニフェストは `gke-demo-manifests/apps/demo-app/` で管理します。
- GitHub Actions がイメージタグを更新し、Argo CD が Git の変更を GKE に同期します。

## Infrastructure CI/CD（Stage 3）

このリポジトリの GitHub Actions は、インフラ単体の検証・管理用です。アプリケーションのリリースに必要な Terraform 操作は `demo-app` のワークフローが実行します。

- 手動 Plan: [.github/workflows/terraform-plan.yml](./.github/workflows/terraform-plan.yml)
- 手動 Apply: [.github/workflows/terraform-apply.yml](./.github/workflows/terraform-apply.yml)

現在は 2 つとも `workflow_dispatch` のみで、GitHub UI から手動実行する構成です。

### 必要な GitHub Secrets

- `GCP_CREDENTIALS_JSON`
  - GCP Service Account の JSON キー全文
  - 最低限、Terraform が使う GKE / GCP API に対する権限が必要

### 推奨設定

- GitHub の `production` Environment に Required reviewers を設定
  （`terraform-apply.yml` は `environment: production` で実行）

### 注意（重要）

現在の Terraform backend は `local` です。
GitHub-hosted runner では各実行の state は別々です。手動 Plan / Apply はローカルの既存環境の state を参照しません。
継続管理する環境で使う場合は、既存 state を GCS などの共有 backend に移行してください。

アプリの一時環境は `demo-app` の **Demo App CI/CD** だけを手動実行します。詳細は [会話摘要](./chat-summary.md) を参照してください。

## 実装済みの内容

- `main.tf` に **GKE クラスタ構成**
- `main.tf` に **Argo CD の Helm リリース構成**
- `outputs.tf` に **出力値定義**

## 過去のローカルデプロイ記録

以下はローカルで実行した当時の記録です。
### 既存の state 管理リソース

- `data.google_client_config.default`
- `google_project_service.container`
- `google_project_service.compute`
- `google_container_cluster.primary`

### Plan の結果

- `helm_release.argocd` の作成が計画されました

Plan サマリー:

- **Plan: 1 to add, 0 to change, 0 to destroy**

Plan 時の出力値:

- `argocd_namespace = "argocd"`
- `argocd_release_name = "argocd"`
- `gke_cluster_endpoint = "35.226.16.3"`
- `gke_cluster_location = "us-central1"`
- `gke_cluster_name = "demo-cluster"`

### Apply の結果

- `helm_release.argocd: Creation complete after 3m22s [id=argocd]`
- `Apply complete! Resources: 1 added, 0 changed, 0 destroyed.`

最終出力値:

- `argocd_namespace = "argocd"`
- `argocd_release_name = "argocd"`
- `gke_cluster_endpoint = "35.226.16.3"`
- `gke_cluster_location = "us-central1"`
- `gke_cluster_name = "demo-cluster"`

## このディレクトリで生成されたファイル

- `main.tf`
- `variables.tf`
- `outputs.tf`
- `terraform.tfstate`
- `terraform.tfstate.backup`
- `tfplan`

## 実行したコマンド

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

## 確認コマンド

```bash
terraform output
terraform state list
```

## Log
```bash
ubuntu@gke-dev:~/work/demo-project-terraform$ terraform plan -out=tfplan
data.google_client_config.default: Reading...
google_project_service.container: Refreshing state... [id=inspiring-being-516406-v8/container.googleapis.com]
google_project_service.compute: Refreshing state... [id=inspiring-being-516406-v8/compute.googleapis.com]
data.google_client_config.default: Read complete after 0s [id=projects/"inspiring-being-516406-v8"/regions/"us-central1"/zones/<null>]
google_container_cluster.primary: Refreshing state... [id=projects/inspiring-being-516406-v8/locations/us-central1/clusters/demo-cluster]

Terraform used the selected providers to generate the following execution plan. Resource
actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # helm_release.argocd will be created
  + resource "helm_release" "argocd" {
      + atomic                     = false
      + chart                      = "argo-cd"
      + cleanup_on_fail            = false
      + create_namespace           = true
      + dependency_update          = false
      + disable_crd_hooks          = false
      + disable_openapi_validation = false
      + disable_webhooks           = false
      + force_update               = false
      + id                         = (known after apply)
      + lint                       = false
      + manifest                   = (known after apply)
      + max_history                = 0
      + metadata                   = (known after apply)
      + name                       = "argocd"
      + namespace                  = "argocd"
      + pass_credentials           = false
      + recreate_pods              = false
      + render_subchart_notes      = true
      + replace                    = false
      + repository                 = "https://argoproj.github.io/argo-helm"
      + reset_values               = false
      + reuse_values               = false
      + skip_crds                  = false
      + status                     = "deployed"
      + timeout                    = 600
      + verify                     = false
      + version                    = "7.7.16"
      + wait                       = true
      + wait_for_jobs              = false
    }

Plan: 1 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + argocd_namespace     = "argocd"
  + argocd_release_name  = "argocd"
  + gke_cluster_endpoint = "35.226.16.3"
  + gke_cluster_location = "us-central1"
  + gke_cluster_name     = "demo-cluster"

────────────────────────────────────────────────────────────────────────────────────────

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tfplan"
ubuntu@gke-dev:~/work/demo-project-terraform$ terraform apply tfplan
helm_release.argocd: Creating...
helm_release.argocd: Still creating... [00m10s elapsed]
helm_release.argocd: Still creating... [00m20s elapsed]
helm_release.argocd: Still creating... [00m30s elapsed]
helm_release.argocd: Still creating... [00m40s elapsed]
helm_release.argocd: Still creating... [00m50s elapsed]
helm_release.argocd: Still creating... [01m00s elapsed]
helm_release.argocd: Still creating... [01m10s elapsed]
helm_release.argocd: Still creating... [01m20s elapsed]
helm_release.argocd: Still creating... [01m30s elapsed]
helm_release.argocd: Still creating... [01m40s elapsed]
helm_release.argocd: Still creating... [01m50s elapsed]
helm_release.argocd: Still creating... [02m00s elapsed]
helm_release.argocd: Still creating... [02m10s elapsed]
helm_release.argocd: Still creating... [02m20s elapsed]
helm_release.argocd: Still creating... [02m30s elapsed]
helm_release.argocd: Still creating... [02m40s elapsed]
helm_release.argocd: Still creating... [02m51s elapsed]
helm_release.argocd: Still creating... [03m01s elapsed]
helm_release.argocd: Still creating... [03m11s elapsed]
helm_release.argocd: Still creating... [03m21s elapsed]
helm_release.argocd: Creation complete after 3m22s [id=argocd]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

argocd_namespace = "argocd"
argocd_release_name = "argocd"
gke_cluster_endpoint = "35.226.16.3"
gke_cluster_location = "us-central1"
gke_cluster_name = "demo-cluster"

```
