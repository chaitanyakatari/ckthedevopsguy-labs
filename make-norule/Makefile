hello:
	@echo "Hello from make"

test: app.py utlis.py test_app.py
	python3 -m unittest

run:
	python3 -m py_compile app.py
	python3 -m unittest
	python3 app.py
