(.venv) D:\\FinSecure-Cloud-v2>cd /d D:\\FinSecure-Cloud-v2



(.venv) D:\\FinSecure-Cloud-v2>

(.venv) D:\\FinSecure-Cloud-v2>python -m pytest -v

========================= test session starts =========================

platform win32 -- Python 3.15.2, pytest-9.2.0, pluggy-1.7.0 -- D:\\FinSecure-Cloud-v2\\.venv\\Scripts\\python.exe

cachedir: .pytest\_cache

rootdir: D:\\FinSecure-Cloud-v2

plugins: anyio-4.16.0

collected 12 items



tests/test\_api.py::test\_health\_endpoints PASSED                  \[  8%]

tests/test\_api.py::test\_create\_and\_get\_customer PASSED           \[ 16%]

tests/test\_api.py::test\_reject\_invalid\_customer\_email PASSED     \[ 25%]

tests/test\_api.py::test\_create\_account\_requires\_existing\_customer PASSED \[ 33%]

tests/test\_api.py::test\_successful\_transfer\_updates\_balances PASSED \[ 41%]

tests/test\_api.py::test\_duplicate\_idempotency\_key\_does\_not\_transfer\_twice PASSED \[ 50%]

tests/test\_api.py::test\_reject\_idempotency\_key\_reused\_with\_different\_payload PASSED \[ 58%]

tests/test\_api.py::test\_reject\_transfer\_with\_insufficient\_balance PASSED \[ 66%]

tests/test\_api.py::test\_reject\_transfer\_between\_same\_account PASSED \[ 75%]

tests/test\_api.py::test\_reject\_transfer\_currency\_mismatch PASSED \[ 83%]

tests/test\_api.py::test\_reject\_transfer\_without\_idempotency\_key PASSED \[ 91%]

tests/test\_api.py::test\_openapi\_documentation\_is\_available PASSED \[100%]



========================== warnings summary ===========================

.venv\\Lib\\site-packages\\fastapi\\testclient.py:1

&#x20; D:\\FinSecure-Cloud-v2\\.venv\\Lib\\site-packages\\fastapi\\testclient.py:1: StarletteDeprecationWarning: Using `httpx` with `starlette.testclient` is deprecated; install `httpx2` instead.

&#x20;   from starlette.testclient import TestClient as TestClient  # noqa



\-- Docs: https://docs.pytest.org/en/stable/how-to/capture-warnings.html

==================== 12 passed, 1 warning in 1.36s ====================



(.venv) D:\\FinSecure-Cloud-v2>python -m compileall app tests

Listing 'app'...

Listing 'tests'...



(.venv) D:\\FinSecure-Cloud-v2>python -m json.tool postman\\FinSecure-Day5.postman\_collection.json > nul



(.venv) D:\\FinSecure-Cloud-v2>

(.venv) D:\\FinSecure-Cloud-v2>git add app tests requirements.txt docs\\day05 postman



(.venv) D:\\FinSecure-Cloud-v2>

(.venv) D:\\FinSecure-Cloud-v2>git status

On branch main

Your branch is up to date with 'origin/main'.



Changes to be committed:

&#x20; (use "git restore --staged <file>..." to unstage)

&#x20;       new file:   app/\_\_init\_\_.py

&#x20;       new file:   app/main.py

&#x20;       new file:   docs/day05/api-documentation.md

&#x20;       new file:   docs/day05/day05-implementation.md

&#x20;       new file:   postman/FinSecure-Day5.postman\_collection.json

&#x20;       new file:   requirements.txt

&#x20;       new file:   tests/test\_api.py





(.venv) D:\\FinSecure-Cloud-v2>

(.venv) D:\\FinSecure-Cloud-v2>git commit -m "Complete Day 5 banking APIs and tests"

\[main 2900829] Complete Day 5 banking APIs and tests

&#x20;7 files changed, 1023 insertions(+)

&#x20;create mode 100644 app/\_\_init\_\_.py

&#x20;create mode 100644 app/main.py

&#x20;create mode 100644 docs/day05/api-documentation.md

&#x20;create mode 100644 docs/day05/day05-implementation.md

&#x20;create mode 100644 postman/FinSecure-Day5.postman\_collection.json

&#x20;create mode 100644 requirements.txt

&#x20;create mode 100644 tests/test\_api.py



(.venv) D:\\FinSecure-Cloud-v2>

(.venv) D:\\FinSecure-Cloud-v2>git push origin main

Enumerating objects: 16, done.

Counting objects: 100% (16/16), done.

Delta compression using up to 8 threads

Compressing objects: 100% (12/12), done.

Writing objects: 100% (14/14), 6.95 KiB | 1.16 MiB/s, done.

Total 14 (delta 0), reused 0 (delta 0), pack-reused 0 (from 0)

To https://github.com/saimukesh21/FinSecure-Cloud-v2.git

&#x20;  e1a48b8..2900829  main -> main



(.venv) D:\\FinSecure-Cloud-v2>

