# 🚀 LinkedIn Post Translator - Requirements

> Transform standard text into high-impact, professional LinkedIn posts using self-hosted open-source AI on AWS.

---

## 🎯 Overview
This project provides a professional, scalable solution for generating LinkedIn-style content via a self-hosted LLM on GPU-accelerated infrastructure in the **eu-north-1** (Stockholm) region.

## 🏗️ Technical Architecture
### 1. Infrastructure (AWS + Terraform)
- **Region**: `eu-north-1` (Stockholm) for modern instances.
- **Compute**: `t3.xlarge` instance (CPU-only) for cost-effective inference.
- **Modular IaC**: Dedicated Terraform modules for VPC, Security, ECR, S3, and Compute.
- **Automated Keys**: Self-generating RSA SSH key pairs with automated local `.pem` file storage.
- **Registry**: **Amazon ECR** for private image storage and fast EC2 internal pulling.
- **Website**: **Amazon S3** static hosting with public-read access.
- **Security**: IAM Instance Profiles for ECR access; Dynamic API Key injection.

### 2. Backend (FastAPI + AI)
- **Runtime**: **Dockerized** Python 3.10+ app.
- **ML Engine**: **Mistral-7B-v0.1** with 4-bit quantization via `bitsandbytes`.
- **Logic**: Structured prompting with `transformers` for professional tone and formatting.

### 3. Frontend (Modern Web UI)
- **Visuals**: Premium Dark-Mode UI with "Inter" and "Outfit" typography.
- **Interactions**: Dual-pane input/output; loading states; copy-to-clipboard.

---

## 🛠️ Functional Requirements
- **High-Quality Output**: Must generate "hook", structured bullets, emojis, and hashtags.
- **Latency**: Targeted < 3s response time on GPU.
- **Security**: Non-public access to the API via an `X-API-Key` requirement.
- **Automation**: Full "No-Touch" end-to-end deployment via `deploy.sh`.

---

## ⚠️ Compliance & Risks
- **Model Licensing**: All use cases must comply with the Mistral-7B license.
- **Cost Management**: GPU instances should be stopped or hibernated when not in use.