# FastAPI Celery Example

A modern FastAPI application with Celery for background task processing, featuring containerized development and production environments.

## Features

- **FastAPI**: High-performance async web framework
- **Celery**: Distributed task queue for background processing
- **Redis**: Message broker and result backend
- **Modern Python tooling**: UV for dependency management, Python 3.13
- **Containerized**: Docker and Docker Compose for easy deployment
- **Development environment**: Devbox for reproducible development setup
- **Task automation**: Just for common commands
- **Auto-reload**: Development mode with file watching

## Quick Start

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) and [Docker Compose](https://docs.docker.com/compose/install/)
- [Just](https://github.com/casey/just) (optional, for convenient commands)

### Running with Docker Compose

1. **Start all services**:

   ```bash
   just start
   # or
   docker compose up
   ```

2. **Test the API**:

   ```bash
   # Add two numbers (creates a background task)
   curl "http://localhost:8000/add/5/3"
   # Returns: {"task_id": "some-uuid"}

   # Get the result
   curl "http://localhost:8000/result/some-uuid"
   # Returns: {"result": 8}
   ```

### Development with Devbox

If you prefer local development:

1. **Install Devbox** (if not already installed):

   ```bash
   curl -fsSL https://get.jetify.com/devbox | bash
   ```

2. **Enter the development environment**:

   ```bash
   devbox shell
   ```

3. **Install dependencies**:

   ```bash
   uv sync
   ```

4. **Start Redis** (in another terminal):

   ```bash
   docker run -p 6379:6379 redis:latest
   ```

5. **Start Celery worker** (in another terminal):

   ```bash
   celery -A src.celery_app worker --loglevel=info
   ```

6. **Start the FastAPI app**:

   ```bash
   fastapi dev src/fastapi_app.py
   ```

## Project Structure

```text
├── src/
│   ├── fastapi_app.py      # FastAPI application
│   ├── celery_app.py       # Celery configuration
│   ├── config.py           # Application configuration
│   └── tasks/
│       ├── __init__.py
│       └── example.py      # Example Celery task
├── docker-compose.yml      # Service orchestration
├── Dockerfile             # Multi-stage container build
├── pyproject.toml         # Python project configuration
├── uv.lock               # Dependency lock file
├── celery.env            # Environment variables for containers
├── devbox.json           # Devbox configuration
└── Justfile              # Task automation
```

## API Endpoints

### `GET /add/{x}/{y}`

Creates a background task to add two numbers.

**Parameters:**

- `x` (int): First number
- `y` (int): Second number

**Response:**

```json
{
  "task_id": "uuid-string"
}
```

### `GET /result/{task_id}`

Retrieves the result of a background task.

**Parameters:**

- `task_id` (string): Task ID returned from the add endpoint

**Response:**

```json
{
  "result": 8
}
```

Or if the task is still processing:

```json
{
  "status": "PENDING"
}
```

## Available Commands (Just)

```bash
just build    # Build Docker images
just start    # Start all services
just stop     # Stop all services
just clean    # Stop services and remove volumes
```

## Architecture

The application consists of three main components:

1. **FastAPI Web Server**: Handles HTTP requests and creates Celery tasks
2. **Celery Worker**: Processes background tasks asynchronously
3. **Redis**: Serves as both message broker and result backend

```mermaid
graph LR
    A[Client] --> B[FastAPI App]
    B --> C[Redis Broker]
    C --> D[Celery Worker]
    D --> E[Redis Result Backend]
    B --> E
```

## Configuration

The application uses environment variables for configuration:

- `CELERY_BROKER_URL`: Redis URL for message broker (default: `redis://localhost:6379/0`)
- `CELERY_RESULT_BACKEND`: Redis URL for result storage (default: `redis://localhost:6379/0`)

In Docker Compose, these are set in `celery.env`.

## Adding New Tasks

1. Create a new task in `src/tasks/`:

   ```python
   from loguru import logger
   from celery_app import app

   @app.task
   def my_new_task(param1, param2):
       logger.info(f"Processing {param1} and {param2}")
       # Your task logic here
       return result
   ```

2. Import and use in `fastapi_app.py`:

   ```python
   from tasks.my_module import my_new_task

   @app.post("/my-endpoint")
   async def my_endpoint(data: dict):
       task = my_new_task.apply_async(args=[data])
       return {"task_id": task.id}
   ```

## Development Notes

- The Docker setup includes auto-reload for both FastAPI and Celery in development mode
- File changes are automatically detected and services restart
- Use `docker compose logs <service>` to view logs for specific services
- The `debug` service in `docker-compose.yml` is commented out but can be used for debugging

## Technologies Used

- **FastAPI**: Modern, fast web framework for Python
- **Celery**: Distributed task queue
- **Redis**: In-memory data structure store
- **UV**: Fast Python package manager
- **Docker**: Containerization platform
- **Devbox**: Development environment manager
- **Just**: Command runner
- **Loguru**: Modern logging library

## License

This project is intended as an example/template for FastAPI + Celery applications.