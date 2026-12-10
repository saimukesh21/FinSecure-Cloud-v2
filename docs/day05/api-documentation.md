\# FinSecure Banking API — Day 5



\## Overview



This service provides development APIs for customers, accounts and transfers.



\- Framework: Python FastAPI

\- API version: 1.0.0

\- Storage: In-memory development storage

\- Currency used by the initial test scenarios: INR

\- Interactive API documentation: `/docs`

\- OpenAPI specification: `/openapi.json`



\## Run locally



Activate the repository virtual environment and run:



```cmd

python -m uvicorn app.main:app --host 127.0.0.1 --port 8000

