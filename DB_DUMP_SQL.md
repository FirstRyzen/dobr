# Vygruzka bazy dannykh v SQL (Supabase/Postgres)

Etot proekt imeet skript dlya sozdaniya polnogo SQL-dampa cherez `pg_dump`.

## 1) Poluchite connection string v Supabase

Supabase Dashboard:

- Project Settings -> Database -> Connection string -> URI

Primer:

`postgresql://postgres:YOUR_PASSWORD@db.YOUR_PROJECT_REF.supabase.co:5432/postgres`

## Vazhno про IPv6 (pochemu mozhet ne podklyuchat'sya db.<ref>.supabase.co)

Direct connection host `db.<ref>.supabase.co` u Supabase chasto rabotaet po IPv6. Esli u vas set'/provayder ne podderzhivaet IPv6, `pg_dump` mozhet ne smoch' podklyuchit'sya.

V etom sluchae nuzhno ispol'zovat' **Session pooler** (Supavisor) connection string (on rabotaet i po IPv4).

Primer Session pooler:

`postgresql://postgres.<ref>:[YOUR-PASSWORD]@aws-1-<region>.pooler.supabase.com:5432/postgres`

## 2) Zadayte SUPABASE_DB_URL (rekomenduetsya)

Variant A: v PowerShell (ne sohranyaya parol v faylah)

```powershell
$env:SUPABASE_DB_URL="postgresql://postgres:YOUR_PASSWORD@db.YOUR_PROJECT_REF.supabase.co:5432/postgres"
npm run dump:sql
```

Variant B: v `.env.local` (tolko lokalno, ne kommitit')

```env
SUPABASE_DB_URL=postgresql://postgres:YOUR_PASSWORD@db.YOUR_PROJECT_REF.supabase.co:5432/postgres
```

## 3) Zapusk dampa

```powershell
npm run dump:sql
```

SQL-fayl budet sohranen v `local-data/backups/sql/backup-*.sql`.

## Esli u vas net SUPABASE_DB_URL ili nuzhen Session pooler (IPv4): interaktivnyy variant

```powershell
npm run dump:sql:interactive -- -ConnectionString 'postgresql://postgres.<ref>:[YOUR-PASSWORD]@aws-1-<region>.pooler.supabase.com:5432/postgres'
```

## Dopolnitel'no

- Tolko shema: `npm run dump:sql -- -SchemaOnly`
- Tolko dannye: `npm run dump:sql -- -DataOnly`
- Tolko vybrannye skhemy: `npm run dump:sql -- -Schemas "public,auth,storage"`

