FROM rocker/tidyverse:4.6.1 AS base

RUN mkdir /home/rstudio/project
WORKDIR /home/rstudio/project

RUN mkdir -p renv
COPY renv.lock renv.lock
COPY .Rprofile .Rprofile
COPY renv/activate.R renv/activate.R
COPY renv/settings.json renv/settings.json

RUN mkdir renv/.cache
ENV RENV_PATHS_CACHE=renv/.cache

RUN Rscript -e "renv::restore(prompt = FALSE)"

###### DO NOT EDIT STAGE 1 BUILD LINES ABOVE ######

FROM rocker/tidyverse:4.6.1

RUN mkdir /home/rstudio/project
WORKDIR /home/rstudio/project
COPY --from=base /home/rstudio/project .

COPY Makefile Makefile
COPY IBH-PC.Rmd IBH-PC.Rmd

RUN mkdir code outputs clean_data report

COPY clean_data/IBHPC_clean.rds clean_data

COPY code code

CMD make && mv IBH-PC.html report