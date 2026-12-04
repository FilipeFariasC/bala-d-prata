#!/bin/sh
# Detect database stack for the dba skill. Read-only; no network; no DB connection; no installs.
set -eu

root="${1:-.}"
cd "$root"

echo "== db stack =="

# Config/env clues
for f in .env.example .env.sample docker-compose.yml compose.yml compose.yaml; do
  [ -f "$f" ] && echo "config: $f"
done

# Compose image clues
for f in docker-compose.yml compose.yml compose.yaml; do
  if [ -f "$f" ]; then
    grep -Ein "postgres|mysql|mariadb|mongo|redis|mssql|sqlserver|oracle|sqlite|cockroach|cassandra" "$f" | head -40 || true
  fi
done

# ORM/migration/schema clues
[ -f prisma/schema.prisma ] && echo "tool: prisma"
[ -f db/schema.rb ] && echo "tool: activerecord-schema"
[ -d db/migrate ] && echo "dir: db/migrate"
[ -d prisma/migrations ] && echo "dir: prisma/migrations"
[ -d migrations ] && echo "dir: migrations"
[ -d db/migrations ] && echo "dir: db/migrations"
[ -d alembic ] && echo "tool: alembic"
[ -f alembic.ini ] && echo "config: alembic.ini"
[ -f liquibase.properties ] && echo "tool: liquibase"
find . -path './.git' -prune -o -path './node_modules' -prune -o -type f \( -name '*flyway*' -o -name '*liquibase*' -o -name '*.sql' \) -print 2>/dev/null | head -40 | sed 's#^\./##' | while IFS= read -r f; do echo "found: $f"; done

# Package/build clues
if [ -f package.json ]; then
  node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('package.json','utf8'));const d={...p.dependencies,...p.devDependencies};const pick=['prisma','@prisma/client','typeorm','sequelize','knex','drizzle-orm','pg','mysql2','better-sqlite3','mongodb','mongoose','kysely','objection'];for(const k of pick){if(d[k]) console.log('dep: '+k+'@'+d[k]);}" 2>/dev/null || true
fi
if [ -f Gemfile ]; then
  grep -E "pg|mysql2|sqlite3|activerecord|sequel|mongoid" Gemfile | head -20 || true
fi
if [ -f requirements.txt ] || [ -f pyproject.toml ]; then
  grep -E "psycopg|asyncpg|SQLAlchemy|alembic|Django|pymysql|mysqlclient|sqlite|pymongo" requirements.txt pyproject.toml 2>/dev/null | head -20 || true
fi
if [ -f pom.xml ]; then
  grep -E "postgresql|mysql|mariadb|ojdbc|sqlserver|h2|flyway|liquibase|jooq|mybatis|spring-data-jpa" pom.xml | head -30 || true
fi
if [ -f build.gradle ] || [ -f build.gradle.kts ]; then
  grep -E "postgresql|mysql|mariadb|ojdbc|sqlserver|h2|flyway|liquibase|jooq|mybatis|spring-data-jpa" build.gradle build.gradle.kts 2>/dev/null | head -30 || true
fi

echo "== cli tools (no installs) =="
for cmd in psql mysql mariadb sqlite3 sqlcmd mongosh redis-cli pg_dump mysqldump; do
  if command -v "$cmd" >/dev/null 2>&1; then echo "tool: $cmd=present"; else echo "tool: $cmd=missing"; fi
done

echo "== safe suggestions (not executed) =="
echo "suggest: review schema/migration files and ORM models"
echo "suggest: EXPLAIN <SELECT ...> (read-only, with timeout)"
echo "suggest: migration status command (read-only), e.g. flyway info / prisma migrate status / rails db:migrate:status"
echo "suggest: query pg_stat_statements/sys.dm_exec_query_stats only if authorized and read-only"
echo "== end =="
