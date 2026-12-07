# Official image and activation pattern:
# https://micromamba-docker.readthedocs.io/en/latest/quick_start.html
FROM mambaorg/micromamba:2.10.0

# XeLaTeX typesets the report's equations, tables, and vector figures directly.
# Debian's package setup creates the TeX formats and font maps in the image.
USER root
RUN apt-get update \
    && apt-get install --yes --no-install-recommends \
       texlive-xetex texlive-latex-extra texlive-fonts-recommended lmodern \
       fonts-noto-core \
    && rm -rf /var/lib/apt/lists/*
USER $MAMBA_USER

COPY --chown=$MAMBA_USER:$MAMBA_USER config/environment.yml /tmp/environment.yml
RUN micromamba config set extract_threads 1 \
    && micromamba install --yes --name base --file /tmp/environment.yml \
    && micromamba clean --all --yes

# The inherited entrypoint activates base for `docker run ... make report`.
# The build-time check uses the activation mechanism documented by the image.
ARG MAMBA_DOCKERFILE_ACTIVATE=1
RUN Rscript --vanilla -e "stopifnot(all(vapply(c('ggplot2','dplyr','readr','tidyr','rmarkdown','knitr','jsonlite','scales'), requireNamespace, logical(1), quietly=TRUE)), capabilities('cairo'))" \
    && make --version \
    && pandoc --version \
    && python3 --version \
    && python3 -c "import pypdf; print('PDF validation:', pypdf.__version__)" \
    && xelatex --version \
    && kpsewhich article.cls \
    && fc-match serif

USER root
RUN mkdir -p /project && chown "$MAMBA_USER:$MAMBA_USER" /project
USER $MAMBA_USER
WORKDIR /project
COPY --chown=$MAMBA_USER:$MAMBA_USER . /project

ENV OMP_NUM_THREADS=1 \
    OPENBLAS_NUM_THREADS=1 \
    MKL_NUM_THREADS=1

CMD ["make", "report"]
