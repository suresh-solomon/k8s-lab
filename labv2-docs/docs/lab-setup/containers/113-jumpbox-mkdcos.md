
# Build a MkDocs Material image with Podman

Podman uses fully qualified image names by default. To allow short names such as `alpine`, configure Docker Hub as an unqualified search registry.

## Configure registry search

For the current user (no `sudo` required):

```bash
mkdir -p ~/.config/containers
printf '[registries.search]\nunqualified-search-registries = ["docker.io"]\n' \
  >> ~/.config/containers/registries.conf
```

For all users (requires `sudo`):

```bash
printf '[registries.search]\nunqualified-search-registries = ["docker.io"]\n' \
  | sudo tee -a /etc/containers/registries.conf
```

## Build the image

The `docker-mkdocs/Dockerfile` installs the MkDocs Material theme and the plugins used by this project. Build it from the `docker-mkdocs` directory:

```bash
cd docker-mkdocs
podman build -t local/mkdocs-material .
```

To serve the documentation with the image, run the `docker-mkdocs/run_shell.sh` helper from the project root.
FROM squidfunk/mkdocs-material
RUN pip install mkdocs-macros-plugin
RUN pip install mkdocs-glightbox
```
docker build -t squidfunk/mkdocs-material .