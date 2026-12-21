import json
from unittest.mock import patch

from fastapi.testclient import TestClient

from app import app

CASES = [
    ("When should a deployment roll back if health probes fail?", "deploy-rollback", "three consecutive"),
    ("How should I check queue backlog and consumer lag?", "queue-backlog", "dead letter"),
    ("When should we renew a TLS certificate before expiry?", "certificate-expiry", "fourteen days"),
    ("How often should I run a database restore drill?", "database-restore", "monthly"),
    ("What is the refund policy for this account?", None, "Insufficient evidence"),
    ("Give me the TLS certificate chain and database restore drill", None, "Insufficient evidence"),
]


def main() -> int:
    results = []
    with patch.dict("os.environ", {"OPENAI_API_KEY": ""}), TestClient(app) as client:
        assert client.get("/healthz").status_code == 200
        assert client.post("/answer", json={"question": "?"}).status_code == 422
        for question, source, snippet in CASES:
            response = client.post("/answer", json={"question": question})
            response.raise_for_status()
            body = response.json()
            passed = body["sources"] == ([source] if source else []) and snippet in body["answer"]
            results.append({"question": question, "expected_source": source, "passed": passed})
    passed = sum(case["passed"] for case in results)
    print(json.dumps({"passed": passed, "total": len(results), "cases": results}, indent=2))
    return int(passed != len(results))


if __name__ == "__main__":
    raise SystemExit(main())
