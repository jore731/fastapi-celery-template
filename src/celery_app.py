from celery import Celery

from config import Config

app = Celery(broker=Config.Celery.BROKER_URL, backend=Config.Celery.RESULT_BACKEND)

# Configure Celery to autodiscover tasks
app.autodiscover_tasks(["tasks"])
