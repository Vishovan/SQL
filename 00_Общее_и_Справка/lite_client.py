"""Small HTTP engine used by the existing helper magics inside Pyodide."""
from __future__ import annotations
import os
import pandas as pd
import requests
from contextlib import contextmanager
from types import SimpleNamespace
from sqlalchemy.dialects.postgresql import dialect

# Queue wait (90s), server work (up to 45s), and HTTP transport margin.
SQL_HTTP_TIMEOUT_SECONDS = 145


class LiteSqlEngine:
    dialect = dialect(paramstyle="named")  # SQL is rendered once; no DBAPI % interpolation.

    def __init__(self, runner, alias):
        self.runner, self.alias = runner, alias

    def _read_result(self, query, limit=100):
        launch = self.runner.course_launch
        if not launch:
            raise ValueError("Сначала выберите курс: runner.connect(course_launch=...)")
        token = os.environ.get("JUPYTERHUB_API_TOKEN", "")
        response = requests.post(self.runner.url_base.rstrip('/') + '/lite/sql/run',
            headers={"Authorization": "Bearer " + token},
            json={"course_launch": launch, "connection": self.alias, "query": query,
                  "limit": min(max(int(limit), 1), 1000)}, timeout=SQL_HTTP_TIMEOUT_SECONDS)
        if not response.ok:
            error = response.json().get("detail", "Ошибка SQL")
            raise RuntimeError(error)
        return response.json()

    def read_query(self, query, limit=100):
        result = self._read_result(query, limit)
        if result.get("truncated"):
            print("Показаны первые строки. Используйте LIMIT для большого результата.")
        return pd.DataFrame(result["rows"], columns=result["columns"])

    def export_query(self, query):
        """One bounded server snapshot; never write a silently truncated CSV."""
        result = self._read_result(query, 1000)
        if result.get("truncated"):
            raise RuntimeError("Экспорт CSV в JupyterLite ограничен 1000 строками. "
                               "Для большей таблицы выберите нужные данные в SQL-ячейке.")
        return pd.DataFrame(result["rows"], columns=result["columns"])

    def dispose(self):
        pass

    def exec_query(self, query):
        launch = self.runner.course_launch
        if not launch:
            raise ValueError("Сначала выберите курс: runner.connect(course_launch=...)")
        token = os.environ.get("JUPYTERHUB_API_TOKEN", "")
        response = requests.post(self.runner.url_base.rstrip('/') + '/lite/sql/exec',
            headers={"Authorization": "Bearer " + token},
            json={"course_launch": launch, "connection": self.alias, "query": str(query)}, timeout=SQL_HTTP_TIMEOUT_SECONDS)
        if not response.ok:
            raise RuntimeError(response.json().get("detail", "Ошибка SQL"))
        return SimpleNamespace(rowcount=response.json().get("rowcount"))

    @contextmanager
    def begin(self):
        # The HTTP endpoint executes the statement in one server transaction.
        yield SimpleNamespace(exec_driver_sql=self.exec_query)