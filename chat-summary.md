# GKE、Argo CD 与 GitOps 运行说明

## 基础设施

- Terraform 的 Plan 和 Apply GitHub Actions 已停用。Terraform 配置继续使用原有的 local backend。
- 工作流中的 Argo CD 仓库凭证与 Application 自动初始化已移除。现有集群及其中已配置的 Application 可以继续使用。

## 应用发布

- `demo-app` 的本地 workflow 版本负责测试、构建和推送镜像，再将镜像版本提交到 GitOps 仓库。发布到远端前，GitHub Actions 仍读取远端分支的 workflow 版本。
- `gke-demo-manifests` 管理应用清单。已有的 Argo CD Application 从 `main` 分支的 `apps/demo-app/` 同步到 `production`。
- App 仓库的发布凭证包括 `GCP_CREDENTIALS_JSON`（推送镜像）与 `MANIFEST_REPO_PAT`（写清单仓库）。GKE 节点服务账号需要仓库级别的 `roles/artifactregistry.reader`。 [Google Cloud 节点服务账号文档](https://docs.cloud.google.com/kubernetes-engine/security/configure-node-service-accounts)
