from loguru import logger

from celery_app import app


@app.task
def example_task(x, y):
    logger.info(f"Adding {x} and {y}!")
    return x + y
