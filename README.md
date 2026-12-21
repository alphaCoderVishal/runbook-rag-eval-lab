# Runbook RAG Evaluation Lab

A FastAPI portfolio demo that answers questions from four synthetic operations runbooks, returns the retrieved source ID, and abstains when keyword evidence is weak or tied. Its deterministic extractive mode runs without an API key. An optional local OpenAI Responses API integration summarizes retrieved evidence and falls back to the extract when the provider fails.

```mermaid
flowchart LR
    Q[Question] --> R[Keyword retrieval]
    D[Synthetic runbooks] --> R
    R -->|Weak or tied evidence| A[Abstain]
    R -->|Single best source| E[Extract with source ID]
    E -->|Optional local API key| G[Generate summary]
```

## Run locally

```sh
python -m pip install -r requirements.txt
python evaluate.py
python -m uvicorn app:app --host 127.0.0.1 --port 8000
```

Open [interactive API docs](http://127.0.0.1:8000/docs). In `POST /answer`, try `{"question":"When should we renew a TLS certificate before expiry?"}`. Then try a refund-policy question to see abstention. The harness checks source selection, answer snippets, abstention, validation and readiness. Its small fixture set measures regression behavior. Generated summaries and general retrieval quality require separate evaluation.

For a local generation test, set `OPENAI_API_KEY` in your environment and optionally set `OPENAI_MODEL`. The question and retrieved synthetic runbook are sent to the model provider on supported queries. Keep API keys out of Git and use synthetic questions. The public demo infrastructure runs without an OpenAI key.

## Docker and Azure

```sh
docker build -t rag-evaluation-lab .
docker run --rm -p 127.0.0.1:8000:8000 rag-evaluation-lab
```

The `infra/` template provisions a public HTTPS Azure Container App in extractive mode with a readiness probe and zero minimum replicas. An authenticated Azure subscription, a public OCI image pinned by digest and a Terraform state location are deployment prerequisites. Azure usage may incur charges. From `infra/`, set `ARM_SUBSCRIPTION_ID`, run `terraform init` and `terraform validate`, then use `terraform plan -var="image=YOUR_PUBLIC_IMAGE_DIGEST_REFERENCE"`. Review the plan before applying. Run `terraform destroy` with the same image value to remove a temporary demo when finished.

## 60-second walkthrough

Start with the certificate question and highlight its source ID. Ask about refunds and show the empty source list. Run `python evaluate.py` and explain what the fixture checks. Close with the Docker image and Azure readiness probe.
