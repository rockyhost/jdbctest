# JDBC Test Console

A lightweight, cross-platform command-line utility for connecting to JDBC databases, running SQL interactively, and inspecting database metadata and foreign-key relationships.

## Features

- **Multiple databases:** Configure named JDBC connections in `jdbc-schema.json`.
- **Extensible drivers:** Place additional JDBC driver JAR files in `<home>/lib`. Drivers for Oracle Database, Microsoft SQL Server, and IBM Db2 are included in the supplied distribution's `lib` directory.
- **Interactive SQL:** Execute SQL statements, including `SELECT` and `UPDATE`, with multiline input terminated by a semicolon (`;`).
- **Schema inspection:** Use `meta` for all tables, `meta <table>` for one table, or `meta <table> <level>` for complete metadata across a foreign-key chain.
- **Relationship-only inspection:** Use `chain <table> <level>` to display foreign-key links and mapped columns without full table metadata.
- **Multiple sessions:** Launch separate query processes for different connections or parallel work.
- **Console and file output:** Results appear on screen and are also written to `output.txt` (see concurrency note below).
- **Cross-platform:** Run on Windows, Linux, and Unix-like systems using the supplied launch scripts.

## Requirements

- A Java runtime compatible with the packaged JDBC tester JAR.
- Network connectivity and credentials for the target database.
- A suitable JDBC driver JAR in `<home>/lib`.
- The supplied `query.cmd` (Windows) or `query.sh` (Linux/Unix) launcher.
- `JAVA_HOME` configured in `env.bat` (Windows) or `env.sh` (Linux/Unix) to point to the installed Java runtime home.

## Installation

1. Extract or clone the project distribution into a working directory (`<home>`).
2. Confirm that the JDBC tester JAR and launcher scripts are available.
3. Put any additional database JDBC driver JARs in `<home>/lib`.
4. **Edit `env.bat` (Windows) or `env.sh` (Linux/Unix) and set `JAVA_HOME` to your Java runtime home directory.**
5. Create or edit `jdbc-schema.json` with your named connections.
6. Start the console using a connection name.

Example layout (actual JAR name may vary):

```text
<home>/
├── query.cmd
├── query.sh
├── env.bat
├── env.sh
├── jdbc-schema.json
├── jdbc-tester.jar
├── lib/
│   ├── <db2-driver>.jar
│   ├── <sqlserver-driver>.jar
│   └── <oracle-driver>.jar
└── output.txt                 # created/updated at runtime
```

## Configure the Java runtime (`JAVA_HOME`)

Before running the query launcher, update the environment script for your operating system so `JAVA_HOME` points to the **Java runtime home directory**, not the `bin` directory.

**Windows: `env.bat`**

```bat
set "JAVA_HOME=C:\Program Files\Java\jre-example"
```

**Linux / Unix: `env.sh`**

```sh
export JAVA_HOME="/opt/java/jre-example"
```

Replace these example paths with the actual installation directory. Confirm that `%JAVA_HOME%\bin\java.exe` (Windows) or `$JAVA_HOME/bin/java` (Linux/Unix) exists. A compatible JDK home also works if supported by the launch scripts. The launchers must load the corresponding environment script for this setting to take effect.

## Configure database connections

The `jdbc-schema.json` file maps connection names to JDBC settings. The following example shows IBM Db2 and Microsoft SQL Server connections. Replace all placeholders with values for your environment.

```json
{
  "dev_db2": {
    "url": "jdbc:db2://<db2-server-host>:<port>/<db-name>",
    "username": "<username>",
    "password": "<initial-password>",
    "driver": "com.ibm.db2.jcc.DB2Driver",
    "wrapUpDisplay": false,
    "showLob": true,
    "maxColumnWidth": 100,
    "maxRows": 0,
    "properties": {
      "currentSchema": "<schema-name>",
      "queryTimeoutInterruptProcessingMode": "2"
    }
  },
  "dev_sqlserver": {
    "url": "jdbc:sqlserver://<sql-server-host>:<port>",
    "username": "<username>",
    "password": "<initial-password>",
    "driver": null,
    "wrapUpDisplay": false,
    "showLob": false,
    "maxColumnWidth": -1,
    "maxRows": 0,
    "properties": {
      "DatabaseName": "<db-name>",
      "Schema": "<schema-name>"
    }
  }
}
```

### Configuration fields

| Field | Purpose |
| --- | --- |
| Connection name (`dev_db2`, etc.) | Name passed to the launcher to select a connection. |
| `url` | JDBC connection URL. |
| `username`, `password` | Database credentials. |
| `driver` | JDBC driver class; `null` uses the application's driver-loading behavior. |
| `wrapUpDisplay` | Application-specific output formatting option. |
| `showLob` | Controls whether LOB values are displayed. |
| `maxColumnWidth` | Configured display width; `-1` disables the configured cap. |
| `maxRows` | Configured row limit; `0` means no application-level row cap. |
| `properties` | Driver-specific connection properties; their meaning and support depend on the JDBC driver. |

**Schema selection:** The metadata reporter uses the connection's resolved current schema (including any driver-supported configuration such as Db2 `currentSchema`) when available. If it cannot resolve a current schema, unqualified metadata requests search all visible schemas. A schema-qualified table name such as `IISZETL.ENTITY_METADATA` overrides the current schema for the root lookup. Referenced tables in other schemas are still followed if declared foreign keys point to them. Setting a property in JSON does not guarantee that a driver applies it; verify the `Schema` line in metadata output.

**Credential handling:** The application is intended to encrypt an initially clear-text password on first launch. Treat the configuration as sensitive **even after encryption**: encryption is not a substitute for access controls. Never commit real passwords, connection secrets, or generated credential material to GitHub. Keep a sanitized example in source control and store actual configuration securely outside shared repositories. Verify encryption behavior in your packaged build before relying on it.

## Start a query session

### Windows

```bat
query.cmd dev_db2
```

### Linux / Unix

```sh
chmod +x query.sh # first time only, if needed
./query.sh dev_db2
```

Use any connection name defined in `jdbc-schema.json`, such as `dev_sqlserver`.

The Java entry point expects **two arguments**: the connection name and JSON configuration path. The supplied launch scripts should pass both:

```sh
java -jar <jdbc-tester-jar> <connection-name> <path-to-jdbc-schema.json>
```

The application initializes JDBC driver loading from `lib`, so start it from the expected working directory unless your launcher explicitly changes directories.

At startup, the utility loads the selected configuration and driver, runs a connection test, and reports success or failure before entering interactive mode.

## Run SQL

Enter a statement at the `>` prompt. End each SQL statement with a semicolon (`;`). Multiline statements are supported.

```sql
SELECT *
FROM LOCATION
WHERE CITY = 'Ottawa';
```

```sql
UPDATE LOCATION
SET CITY = 'Ottawa'
WHERE IIS_ID = 123;
```

**Caution:** `UPDATE` and other modifying SQL statements can change live data. Verify the target connection and `WHERE` clause. Transaction and commit behavior depends on JDBC execution and database configuration.

## Inspect database metadata

### All tables

```text
> meta
```

Displays complete metadata for tables in the resolved current schema, or all visible schemas when no current schema can be resolved.

### One table

```text
> meta location;
```

Displays the selected table's columns, primary keys, foreign keys, and indexes. An explicit schema is also accepted, for example `meta IISZETL.LOCATION`.

Example output (illustrative schema):

```text
Database : DB2
Driver : IBM Data Server Driver for JDBC and SQLJ
Schema : MySchema

================================================================================
TABLE: MySchema.LOCATION
================================================================================

Columns:
--------------------------------------------------------------------------------
 IIS_ID INTEGER (10) NOT NULL
 SRC_SYS_ID SMALLINT (5) NOT NULL
 COUNTRY_SUB_DIV INTEGER (10) NULL
 CITY VARCHAR (60) NULL
 POSTAL_CODE VARCHAR (15) NULL
 COUNTRY INTEGER (10) NULL
 LOCATION_TYPE INTEGER (10) NULL
 LOCATION_NAME VARCHAR (100) NULL
 CROSS_STR_INTRS_1 VARCHAR (140) NULL
 CROSS_STR_INTRS_2 VARCHAR (140) NULL
 LOT_NO_LEGAL_INFO VARCHAR (25) NULL
 REMARKS VARCHAR (1200) NULL
 BUILDING_NAME VARCHAR (80) NULL
 LATITUDE VARCHAR (25) NULL
 LONGITUDE VARCHAR (25) NULL
 STREET_ADDRESS VARCHAR (90) NULL

Primary Keys:
--------------------------------------------------------------------------------
 <unnamed>
  IIS_ID

Foreign Keys:
--------------------------------------------------------------------------------
 C02LOCTN
  IIS_ID -> MySchema.ENTITY_METADATA(IIS_ID)
 C04LOCTN
  COUNTRY -> MySchema.ORIGINAL_COUNTRY(SEQUENCE_NO)
 C03LOCTN
  COUNTRY_SUB_DIV -> MySchema.ORIGINAL_COUNTRY_SUB_DIVISION(SEQUENCE_NO)
 C01LOCTN
  LOCATION_TYPE -> MySchema.ORIGINAL_LOCATION_TYPE(SEQUENCE_NO)

Indexes:
--------------------------------------------------------------------------------
 P00LOC (Unique: true)
  IIS_ID (ASC)
```

### Complete metadata chain: `meta <table> <level>`

```text
> meta entity_metadata 2
```

Displays complete metadata for the root table and all tables it references directly through declared foreign keys. Each table's columns, primary keys, foreign keys, and indexes are shown. Relationships are also printed with source and target columns.

For example, with the supplied Db2 relationship sample:

```text
TABLE LEVEL: 1
TABLE: IISZETL.ENTITY_METADATA
... complete metadata ...

RELATIONSHIP (Level 1 -> 2)
 From : IISZETL.ENTITY_METADATA
 To   : IISZETL.ORIGINAL_JURISDICTION
 FK   : C05ENTMD
 Join : JURISDICTION -> SEQUENCE_NO

... other direct relationships ...

TABLE LEVEL: 2
TABLE: IISZETL.ORIGINAL_JURISDICTION
... complete metadata ...
```

### Relationship-only chain: `chain <table> <level>`

```text
> chain entity_metadata 2
```

Displays **only** the foreign-key relationships and the mapped source/target columns. It does not print table columns, primary-key sections, foreign-key metadata sections, or indexes.

Example:

```text
================================================================================
TABLE RELATIONSHIP CHAIN
================================================================================
Root Table : entity_metadata
Max Level  : 2

LEVEL 1: IISZETL.ENTITY_METADATA
--------------------------------------------------------------------------------

  FK: C05ENTMD
    IISZETL.ENTITY_METADATA.JURISDICTION -> IISZETL.ORIGINAL_JURISDICTION.SEQUENCE_NO

  FK: C01ENTMD
    IISZETL.ENTITY_METADATA.SECURITY_LEVEL -> IISZETL.SECURITY_LEVEL.SECURITY_LEVEL

  FK: C04ENTMD
    IISZETL.ENTITY_METADATA.SRC_OBJ_TYPE_ID -> IISZETL.SOURCE_OBJECT_TYPE.SRC_OBJ_TYPE_ID

  FK: C03ENTMD
    IISZETL.ENTITY_METADATA.SRC_SYS_ID -> IISZETL.SOURCE_SYSTEM.SRC_SYS_ID
```

### How levels work

**Levels count tables, not relationship hops.** Level 1 is the root table; level 2 includes directly referenced tables; level 3 includes tables referenced by level-2 tables.

| Level | `meta <table> <level>` | `chain <table> <level>` |
| --- | --- | --- |
| 1 | Complete metadata for root table | Root table name only; no links yet |
| 2 | Complete metadata for root and directly referenced tables | Direct foreign-key relationships (level 1 to 2) |
| 3 | Complete metadata through level 3 | Relationships from levels 1 and 2 to their referenced tables |

For example, `chain entity_metadata 3` additionally shows these links if present:

```text
IISZETL.ORIGINAL_JURISDICTION.CODE -> IISZETL.IIS_JURISDICTION.CODE
IISZETL.SOURCE_SYSTEM.SECURITY_ASPECT -> IISZETL.SECURITY_ASPECT.SECURITY_ASPECT
```

Both chain commands traverse **imported foreign keys** from the referencing table's FK column to the referenced table's key column. They use breadth-first traversal, visit each table only once for expansion, and avoid infinite loops. Multiple foreign keys to the same table can still be displayed individually. They do **not** automatically discover reverse relationships from other tables that reference the root.

**Why `meta table 2` may show more foreign keys than `chain table 2`:** Full metadata includes all declared foreign keys of every displayed table, even if their targets are beyond level 2. The relationship-only command displays only links within the requested traversal depth. For example, `meta entity_metadata 2` shows the `ORIGINAL_JURISDICTION.CODE` foreign key in that table's metadata, but `chain entity_metadata 2` does not traverse it; use level 3 to see that link in the relationship chain.

**Identifiers:** Unquoted SQL names may be case-folded by the database, while JDBC metadata patterns can be case-sensitive. For Db2, unquoted names are normally stored in uppercase. If `meta entity_metadata` finds nothing but `SELECT * FROM entity_metadata` works, check that the reporter normalizes identifier case for metadata lookup, or try `meta IISZETL.ENTITY_METADATA`. Quoted case-sensitive identifiers require exact handling.

## Interactive commands

| Command | Description |
| --- | --- |
| `SELECT ...;` | Execute a query. |
| `UPDATE ...;` | Execute a data-modifying statement. |
| `meta` | Display complete metadata for all tables in the current schema (or all visible schemas if unresolved). |
| `meta <table>` | Display complete metadata for a specific table. A trailing `;` is accepted. |
| `meta <table> <level>` | Display complete metadata for the root and referenced tables through the specified level. |
| `chain <table> <level>` | Display only foreign-key relationships through the specified level. |
| `clear` or `cls` | Clear the terminal screen. |
| `exit` or `quit` | End the session. |

Commands are matched without regard to letter case; `level` must be an integer **greater than or equal to 1**. A schema-qualified table name is accepted. SQL input is accumulated until a line ends in `;`. Commands are recognized at the start of a new input, not inside a multiline SQL statement.

## Output logging and concurrent sessions

Query output is shown in the terminal and written to `output.txt`. You can start multiple independent query processes, for example one for `dev_db2` and another for `dev_sqlserver`.

**Concurrency note:** If multiple processes write to the same `output.txt`, output may interleave or be overwritten depending on the file-writing implementation. For reliable per-session logs, use separate working directories or confirm that the launcher/logger supports distinct output paths. The Java entry point shown does not itself establish how output-file synchronization works.

## Troubleshooting

- **`Failed to load JDBC libraries`:** Check the `lib` directory and driver JAR compatibility.
- **Configuration or connection name not found:** Verify the JSON file path and the exact connection key.
- **Connection test fails:** Check host, port, database name, credentials, network access, and driver-specific properties.
- **`meta <table>` finds nothing but SQL works:** Check JDBC metadata identifier casing, the current schema, and metadata permissions. Try a schema-qualified uppercase Db2 name.
- **Unexpected tables from other schemas:** Confirm that the connection's current schema is resolved and applied; when unresolved, root-table discovery searches all visible schemas.
- **`chain <table> 1` prints no links:** This is expected; use level 2 for direct relationships.
- **`meta <table> 2` shows an FK missing from `chain <table> 2`:** The FK may belong to a level-2 table and point to level 3. Use `chain <table> 3`.
- **No foreign-key relationships:** Verify declared constraints and metadata permissions; relationships inferred only by application code are not included.
- **`java` not found:** Verify `JAVA_HOME` and that its `bin` directory contains the Java executable.
- **Script works only from one directory:** Check whether the launcher sets the working directory before starting Java.

## Security notes

- Do not commit `jdbc-schema.json` with real credentials or publish `output.txt` containing database results.
- Restrict file permissions on local configuration and output files.
- Prefer read-only database credentials for exploration; use write access only when required.
- Use approved TLS/SSL connection settings and credential handling for your environment.

## License

No license has been specified. Add a `LICENSE` file if you intend to define reuse and redistribution terms.
