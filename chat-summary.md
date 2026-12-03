# 会话摘要（GKE + Argo CD + CI/CD）

## 已完成的历史操作

- 上次会话记录了本地 Terraform apply、Argo CD 登录、私有仓库鉴权与漂移排查，以及当时 `Synced / Healthy`、Deployment 3 个副本 Running 的结果。
- 本次检查确认本地 Terraform state 中有 GKE 集群与 Argo CD Helm release。云端资源当前状态和 GitHub Actions 的完整运行结果仍待实测。

## 当前流程

- 应用只通过 GitOps 部署。发布入口是 `demo-app` 的 **Demo App CI/CD**，唯一的应用清单目录是 `gke-demo-manifests/apps/demo-app/`。点击 **Run workflow** 启动自动化，Argo CD 负责将 Git 中的清单同步到集群。
- `demo-project-terraform` 提供 GKE Autopilot 和 Argo CD 的 Terraform 配置。单独的 Plan 与 Apply workflow 均为手动触发。
- `demo-app` 的 **Demo App CI/CD** 是临时环境的单一入口。流程先测试、构建并推送唯一标签的镜像，再创建本次运行专用的 GKE 集群和 Argo CD，更新 Manifest 仓库的 `main`，创建仓库凭证与 Application，等待目标 Git revision 同步和新镜像 rollout，再销毁本次运行的基础设施。
- `gke-demo-manifests` 的 `argocd/application.yaml` 指向本仓库的 `main`，同步 `apps/demo-app` 到 `production`。Flask 镜像以非 root 用户运行，通过清单中的 `PORT=8080` 对齐现有探针与 Service。公开 nginx 镜像仍可作为首次发布前的占位镜像。
- 临时集群名称为 `demo-ci-<run_id>-<run_attempt>`。同一仓库的 App workflow 串行更新 GitOps 清单。Git 中的镜像版本更新和已推送的镜像会保留。
- Terraform 目前使用 local backend。App workflow 的 apply/destroy 在同一个 runner 上使用同一份 state。runner 中断或清理失败时，云资源可能残留。单独的 Terraform Plan/Apply workflow 也各用自己的 state，维护原有 `demo-cluster` 时应继续使用原本的本地 state，或先迁移到远程 backend。

## 首次手动运行前

1. 先发布 Manifest 仓库的改动到 `main`，再发布 App workflow 和 Dockerfile。GitHub Actions 从远端仓库读取这些文件。
2. 在 `demo-app` 仓库或其 `production` Environment 配置 `GCP_CREDENTIALS_JSON`、`INFRA_REPO_PAT`（读基础设施仓库）、`MANIFEST_REPO_PAT`（写清单仓库的 `main`）和 `ARGOCD_REPO_PAT`（Argo CD 只读清单仓库）。确保 `main` 的分支规则允许该流程推送镜像版本。
3. 确认 Artifact Registry 的 `asia-east1/demo-app` 仓库存在。流水线使用的服务账号需要创建和销毁基础设施、访问 GKE Kubernetes API 及推送镜像。GKE 节点服务账号需要仓库级别的 `roles/artifactregistry.reader`。[Google Cloud 节点服务账号文档](https://docs.cloud.google.com/kubernetes-engine/security/configure-node-service-accounts)
4. 从 `demo-app` 手动运行 **Demo App CI/CD**，确认新镜像 rollout 和 Terraform destroy 两步成功。如果清理失败，按日志里的临时集群名称查找残留资源。
