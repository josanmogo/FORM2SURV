FROM rocker/shiny:4.4.1

WORKDIR /srv/shiny-server/FORM2SURV
COPY . /srv/shiny-server/FORM2SURV

RUN R -q -e "install.packages('renv', repos='https://cloud.r-project.org'); renv::restore(prompt = FALSE)"

EXPOSE 3838
CMD ["R", "-q", "-e", "shiny::runApp('/srv/shiny-server/FORM2SURV', host='0.0.0.0', port=3838)"]
