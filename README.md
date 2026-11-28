# MLOps-Lab1

[![CI](https://github.com/mgeorgihris/MLOps-Lab1/actions/workflows/CI.yml/badge.svg)](https://github.com/mgeorgihris/MLOps-Lab1/actions/workflows/CI.yml)

## About the project

This is the first lab of an incremental MLOps project. The project will end up
being a tool to classify images with a deep learning model. In this first stage
the basic logic is built, together with a Command Line Interface (CLI), a REST API
and a Continuous Integration (CI) pipeline with GitHub Actions.

For now, the application can:

- **Predict the class of an image.** The class is chosen randomly from a list of
  class names (`cat`, `dog`, `bird`, `car`, `flower`), because there is no model yet.
- **Resize an image** to a given width and height.
- **Convert an image to grayscale.**

## Project structure

```
.
├── .github/workflows/CI.yml    # CI pipeline (GitHub Actions)
├── api/
│   ├── __init__.py
│   └── api.py                  # REST API (FastAPI)
├── cli/
│   ├── __init__.py
│   └── cli.py                  # Command Line Interface (click)
├── mylib/
│   ├── __init__.py
│   └── image_processing.py     # Logic: predict, resize and grayscale
├── templates/
│   └── home.html               # Home page of the API
├── tests/
│   ├── test_logic.py           # Tests of the logic
│   ├── test_cli.py             # Tests of the CLI
│   └── test_api.py             # Tests of the API
├── Makefile                    # Commands to install, format, lint and test
├── pyproject.toml              # Dependencies of the project
├── uv.lock                     # Exact version of every dependency
└── .python-version             # Python version (3.13)
```

## Setup

The project uses [uv](https://docs.astral.sh/uv/) to manage the virtual
environment and the dependencies, with a fixed Python version (3.13).

```bash
git clone https://github.com/mgeorgihris/MLOps-Lab1.git
cd MLOps-Lab1
make install      # installs uv (if needed) and the dependencies (uv sync --locked)
```

## Usage

### Command Line Interface

```bash
# Predict the class of an image
uv run python -m cli.cli predict photo.jpg

# Resize an image to 224 x 224 pixels (saved as photo_resized.jpg, or use -o)
uv run python -m cli.cli resize photo.jpg 224 224
uv run python -m cli.cli resize photo.jpg 224 224 -o small.png

# Convert an image to grayscale (saved as photo_gray.jpg, or use -o)
uv run python -m cli.cli grayscale photo.jpg

# Show the help
uv run python -m cli.cli --help
```

### API

Start the API (with automatic reload) and open <http://localhost:8000>:

```bash
make run-api            # or: uv run python -m api.api
```

The interactive documentation, where you can try every endpoint, is in
<http://localhost:8000/docs>.

| Method | Endpoint     | Input (form data)               | Output                         |
| ------ | ------------ | ------------------------------- | ------------------------------ |
| GET    | `/`          | -                               | Home page (HTML)               |
| GET    | `/health`    | -                               | `{"status": "ok"}`             |
| POST   | `/predict`   | `file`                          | JSON with the predicted class  |
| POST   | `/resize`    | `file`, `width`, `height`       | The resized image (PNG)        |
| POST   | `/grayscale` | `file`                          | The grayscale image (PNG)      |

Errors: an uploaded file that is not a valid image, or a width/height that is not
positive, returns a `400`; missing or non-numeric fields return a `422`.

Examples with `curl`:

```bash
curl http://localhost:8000/health
curl -X POST http://localhost:8000/predict -F "file=@photo.jpg"
curl -X POST http://localhost:8000/resize -F "file=@photo.jpg" -F "width=224" -F "height=224" -o resized.png
```

## Development

The `Makefile` defines the commands used both locally and in the CI pipeline:

| Command             | What it does                                                          |
| ------------------- | --------------------------------------------------------------------- |
| `make install`      | Installs uv (if needed) and the dependencies (`uv sync --locked`)     |
| `make format`       | Formats the code with `black`                                         |
| `make format-check` | Checks the format without modifying the code (used in the CI)         |
| `make lint`         | Lints the code with `pylint`                                          |
| `make test`         | Runs the tests with `pytest` (fails if the coverage is below 90%)     |
| `make run-api`      | Runs the API locally with automatic reload                            |
| `make refactor`     | `format` + `lint`                                                     |
| `make all`          | `install` + `format-check` + `lint` + `test` (what the CI does)       |

If you modify `pyproject.toml`, run `uv lock` and commit the updated `uv.lock`
(`make install` fails if it is out of date).

## Continuous Integration

The workflow in `.github/workflows/CI.yml` runs on every push and pull request to
`main`. In a single job (`build`, on `ubuntu-latest`) it:

1. Checks out the repository.
2. Installs uv with Python 3.13.
3. Installs the dependencies (`make install`).
4. Checks the format (`make format-check`).
5. Lints the code (`make lint`).
6. Runs the tests (`make test`).

The badge at the top of this file shows whether the last run passed.
