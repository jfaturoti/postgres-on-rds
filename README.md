# PostgreSQL on Amazon RDS: hands-on lab

Create a free-tier PostgreSQL instance on Amazon RDS, allow a single client address to reach it, connect with `psql`, and run a first set of SQL checks. The lab also covers the cleanup steps that keep the account from being billed.

## Before you start

- An AWS account with a root or IAM user that can use RDS and EC2 (security groups).
- A client machine with `psql` (PostgreSQL 16 or newer). On Debian or Ubuntu: `sudo apt install postgresql-client`.
- Your public IP address. Find it at https://checkip.amazonaws.com.
- Optional: the AWS CLI (`aws`) for the scripts in `scripts/`.

## Concepts in brief

- **Shared responsibility.** AWS runs the hardware, the host OS, and engine patching. You are responsible for who can reach the database, which users exist and what they can do, and the data you store.
- **Managed versus self-managed.** RDS handles backups, patching, and failover options. On EC2 you run PostgreSQL yourself. RDS gives you no shell on the host, so engine settings change through parameter groups.
- **Region.** This lab uses `us-east-1` (N. Virginia). Keep the instance and its security group in the same region.

## 1. Sign in and choose a region

1. Sign in at https://console.aws.amazon.com/ as a root or IAM user.
2. Switch the region to **us-east-1** using the selector in the top right.

## 2. Create the instance

1. Open **RDS** (search for "RDS" in the top search bar), then **Databases**, then **Create database**.
2. Choose **Easy create**, then **PostgreSQL**.
3. Set **DB instance size** to **Free tier** and **DB instance identifier** to `awspgdb`.
4. Set the master username to `postgres`. Choose a strong master password and store it in a password manager. Do not write it in this repo.
5. Click **Create database**. Creation takes several minutes. Wait for the status to show **Available**.

## 3. Record the endpoint

Open the database, then find **Endpoint** and **Port** under **Connectivity & security**. Copy them into a local `.env` file, using `.env.example` as the template. The `.env` file is ignored by git.

## 4. Allow access from your IP only

The lab's default instructions open port 5432 to the whole internet. Restrict it to your own address instead.

1. Under **Connectivity & security**, note the VPC security group.
2. Set **Publicly accessible** to **Yes** under **Modify** (only if you need access from outside the VPC). Apply the change immediately.
3. Add an inbound rule to that security group:
   - Type: PostgreSQL, protocol TCP, port 5432
   - Source: **My IP** (this fills in your address with `/32`)

Or run `scripts/allow_my_ip.sh` if you have the AWS CLI configured.

## 5. Connect with psql

```bash
cp .env.example .env        # then edit it with your endpoint
set -a; source .env; set +a
./scripts/connect.sh
```

`connect.sh` uses `sslmode=require`, so the connection is encrypted. You will be prompted for the master password.

Inside psql, check the connection:

```sql
SELECT version();
\conninfo
\dt
```

If you get `FATAL: database "awspgdb" does not exist`, use `PGDATABASE=postgres`. The default database is `postgres`.

## 6. Create a sample schema and check the indexes

Run `sql/03_sample_schema.sql` as the master user. It builds a small schema with a `jsonb` column, a GIN index for containment queries, a BRIN index on a time-ordered table, and a foreign key with its supporting index. Then run the checks in `sql/04_checks.sql`.

```bash
psql "host=$PGHOST port=$PGPORT dbname=$PGDATABASE user=$PGUSER sslmode=require" -f sql/03_sample_schema.sql
psql "host=$PGHOST port=$PGPORT dbname=$PGDATABASE user=$PGUSER sslmode=require" -f sql/04_checks.sql
```

## 7. Create roles and least-privilege access

Run `sql/02_roles.sql` as the master user, after step 6, because it grants on the `lab` schema that step 6 creates. It creates two login roles: `lab_reader` (read-only) and `app_user` (read and write). Set their passwords from inside psql with `\password lab_reader` and `\password app_user`, so a password never goes into a file. The script is safe to run again: it creates each role only if it is missing.

```bash
psql "host=$PGHOST port=$PGPORT dbname=$PGDATABASE user=$PGUSER sslmode=require" -f sql/02_roles.sql
```

Permissions must be granted at three levels: the database, the schema, and the table. A role with only table-level grants still cannot reach the table if it lacks access to the schema.

## 8. Clean up (required to stop charges)

Delete the instance when you finish. A running instance keeps billing after the free tier and the credits run out.

1. Run `sql/99_cleanup.sql` to drop the lab objects if you want to keep the instance for a while.
2. To delete the instance, use the console (**Actions → Delete**, and uncheck "Create final snapshot" only if you're sure you don't need it), or run `scripts/delete_instance.sh`. The script will not run unless you set `CONFIRM_DELETE=awspgdb`.
3. Remove the inbound rule you added in step 4.

## Going beyond the lab

- Production databases belong in private subnets with no public access. Reach them through a VPN, a bastion host, or an application in the same VPC.
- Encryption at rest is available through AWS KMS. Connections should use TLS (`sslmode=verify-full` with the RDS CA bundle).
- IAM database authentication avoids long-lived passwords for some workloads.
- Automated backups and Multi-AZ need planning and cost more than the free tier.

## Repository layout

```
README.md                 this guide
.env.example              connection settings template (copy to .env, never commit .env)
scripts/connect.sh        psql connection with TLS
scripts/allow_my_ip.sh    adds a 5432 inbound rule for your current IP (AWS CLI)
scripts/delete_instance.sh deletes the instance only with CONFIRM_DELETE set
sql/01_first_queries.sql  first queries after connecting
sql/02_roles.sql          read-only and read-write login roles (run after 03)
sql/03_sample_schema.sql  sample tables, jsonb, GIN, BRIN, foreign key index
sql/04_checks.sql         checks on the sample schema
sql/99_cleanup.sql        drops the lab objects
```
