# Demo: Automating Recommendations from Azure Arc with an AI Agent

`Arc API → Function App → AI Foundry → Logic Apps → Monitoring`

> - Function App is the central orchestrator for ingestion and enrichment.
> - AI Foundry provides decision intelligence.
> - Logic Apps executes or escalates actions.
> - Monitoring ensures observability and compliance.

> **Important: conceptual architecture**
> This repository provisions a demo infrastructure foundation, not a working
> agent. It contains no recommendation-ingestion Function code, model
> deployment, decision logic, executable Logic App workflow, approval flow or
> Power BI report. The flow below describes components you would need to build
> and validate. Use human review for consequential actions; generated
> recommendations alone are not authorization to execute changes.

| **Category**                   | **Components**| **Purpose**                                                                                                      |
|--------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------|
| **Core Components**            | - **Azure Arc API**<br>- **Resource Group**<br>- **Subscription**| - Source of recommendations (DR, security, performance, compliance) for on-prem and hybrid assets.<br>- Groups all resources under a single RG and subscription scope. |
| **Data Engineering Pipeline**  | - **Function App**<br>  *Every Function App requires a General-Purpose v2 Storage Account for triggers, state, and logging.*<br>- **App Service Plan** (Consumption/Premium SKU)<br>  *The App Service Plan can be serverless (Consumption) or a dedicated tier (Premium/Dedicated).*<br>- **Storage Account** (General Purpose v2 for Functions runtime) | Hosts and scales your ingestion/enrichment logic; fetches recommendations and sends them to AI for processing.   |
| **AI Layer**                   | **AI Foundry**| Classifies severity, summarizes actions, prioritizes recommendations, and suggests auto-execute vs manual review. |
| **Automation & Orchestration** | **Logic Apps**| Proposed approval and action workflows; neither is implemented in this repository. |
| **Monitoring & Governance**    | - **Azure Monitor + Log Analytics Workspace**<br>- **Power BI**| Tracks pipeline health, AI decisions, execution outcomes; visualizes trends, compliance, and automation SLAs.    |

## Overview 

> The [Terraform infrastructure guide](https://cloud2br-msftlearninghub.github.io/AzureArcRecommendations-AI-Agent/terraform/) provisions supporting resources, not the application or workflow. The sample uses public network access, shared storage keys, and a placeholder SQL password; it requires security and identity configuration before handling real data.

> **Recommendation sources:** Identify the relevant service and API for each
> use case rather than assuming a single Azure Arc API supplies every
> recommendation. For example, [Azure Advisor recommendations for Arc-enabled servers](https://learn.microsoft.com/en-us/azure/azure-arc/servers/resolve-azure-advisor-recommendations)
> address specific connectivity and identity issues; other scenarios may use
> different Azure services and permissions.


<div align="center">
  <img src="https://github.com/user-attachments/assets/48774cdd-ba27-404c-b7fc-a124fd176e2a" alt="Centered Image" style="border: 2px solid #4CAF50; border-radius: 5px; padding: 5px;"/>
</div>

<details markdown="1">
<summary><b> Proposed workflow details (not implemented) </b> (Click to expand)</summary>
      
1. Recommendation sources
      - Choose and integrate the appropriate service APIs and permissions for the recommendations in scope.
2. Function App (with App Service Plan + Storage Account): Ingest and process recommendations.
      - Periodically calls Azure Arc API to fetch recommendations.
      - Stores raw data temporarily in the Storage Account.
      - Sends the data to the AI layer for enrichment.
3. AI Foundry: Adds intelligence to the pipeline.
      - Receives raw recommendations from the Function App.
      - Uses LLM models to:
          - Classify severity (High/Medium/Low).
          - Summarize recommendations in plain language.
          - Suggest whether to auto-execute or require manual review.
      - Returns enriched recommendations back to the Function App for storage and orchestration.
4. Logic Apps: Orchestrates actions based on AI decisions.
      - Reads enriched recommendations.
      - Route proposals to an authorized human for review and approval.
      - If automating low-risk actions, implement explicit allowlists, independent authorization, safeguards and audit trails.
5. Monitoring & Governance:
      - **Azure Monitor + Log Analytics Workspace**:
          - Collects telemetry from Function App, Logic Apps, and AI calls.
          - Tracks pipeline health, execution outcomes, and AI decision logs.
      - **Power BI**: Connects to Log Analytics or SQL data to visualize.
          - Number of recommendations processed.
          - Auto-executed vs manual approvals.
          - SLA compliance and risk reduction trends.
</details>
