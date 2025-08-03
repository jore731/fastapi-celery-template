from celery.result import AsyncResult
from fastapi import FastAPI

from tasks import example_task

app = FastAPI()


@app.get("/add/{x}/{y}")
async def add(x: int, y: int):
    task = example_task.apply_async(args=[x, y])
    return {"task_id": task.id}


@app.get("/result/{task_id}")
async def get_result(task_id: str):
    task_result = AsyncResult(task_id)
    if task_result.state == "SUCCESS":
        return {"result": task_result.result}
    else:
        return {"status": task_result.state}
