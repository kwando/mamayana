reset:
  psql -d mamayana -c "DROP TABLE IF EXISTS mamayana_jobs;"
  psql -d mamayana < src/mamayana/sql/setup.sql
  gleam run -m squirrel
