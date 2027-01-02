FROM docker.io/squidfunk/mkdocs-material:latest
RUN apk add --no-cache curl tar make graphviz
RUN curl -fsSL https://d2lang.com/install.sh | sh -s --
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt