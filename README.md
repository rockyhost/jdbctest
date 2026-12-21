# JDBC Test Console

A lightweight, cross-platform command-line utility for connecting to JDBC databases, running SQL interactively, and inspecting database metadata.

## Features

- **Multiple databases:** Configure named JDBC connections in `jdbc-schema.json`.
- **Extensible drivers:** Place additional JDBC driver JAR files in `<home>/lib`. Drivers for Oracle Database, Microsoft SQL Server, and IBM Db2 are included in the supplied distribution's `lib` directory.
- **Interactive SQL:** Execute SQL statements, including `SELECT` and `UPDATE`, with multiline input terminated by a semicolon (`;`).
- **Schema inspection:** Use `meta` to inspect all tables or `meta <table>` to inspect one table, including columns, primary keys, foreign keys, and indexes.
- **Multiple sessions:** Launch separate query processes for different connections or parallel work.
- **Console and file output:** Results appear on screen and are also written to `output.txt` (see the concurrency note below).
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
4. **Edit `env.bat` (Windows) or `env.sh` (Linux/Unix) and set `JAVA_HOME` to your JRE home directory.**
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

Before running the query launcher, update the environment script for your operating system so `JAVA_HOME` points to the **Java runtime (JRE) home directory**, not the `bin` directory.

**Windows: `env.bat`**

```bat
set "JAVA_HOME=C:\Program Files\Java\jre-example"
```

**Linux / Unix: `env.sh`**

```sh
export JAVA_HOME="/opt/java/jre-example"
```

Replace these example paths with the actual JRE installation directory. Confirm that `%JAVA_HOME%\bin\java.exe` (Windows) or `$JAVA_HOME/bin/java` (Linux/Unix) exists. A compatible JDK home can also provide the Java runtime if the launch scripts support it. The launchers must load the corresponding environment script for this setting to take effect.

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
| `maxColumnWidth` | Configured display width; `-1` is used in the SQL Server example. |
| `maxRows` | Configured row limit; `0` is used in the examples. |
| `properties` | Driver-specific connection properties. |

**Credential handling:** The application is intended to encrypt an initially clear-text password on first launch. Treat the configuration as sensitive **even after encryption**: encryption is not a substitute for access controls. Never commit real passwords, connection secrets, or generated credential material to GitHub. Keep a sanitized example in source control and store actual configuration securely outside shared repositories. Verify the encryption behavior in your packaged build before relying on it.

## Start a query session

### Windows

```bat
query.cmd dev_db2
```

### Linux / Unix

```sh
chmod +x query.sh  # first time only, if needed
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
> SELECT *
  FROM LOCATION
  WHERE CITY = 'Ottawa';
```

```sql
> UPDATE LOCATION
  SET CITY = 'Ottawa'
  WHERE IIS_ID = 123;
```

**Caution:** `UPDATE` and other modifying SQL statements can change live data. Use an appropriate account and verify the target connection and `WHERE` clause before executing them. Transaction/commit behavior depends on the application's JDBC execution implementation and database configuration.

## Inspect database metadata

### All tables

```text
> meta
```

Displays schema metadata for the tables accessible through the selected connection.

### One table

```text
> meta location;
```

Example output (illustrative schema):

```text
Database : DB2
Driver   : IBM Data Server Driver for JDBC and SQLJ
Schema   : MySchema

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

## Interactive commands

| Command | Description |
| --- | --- |
| `SELECT ...;` | Execute a query. |
| `UPDATE ...;` | Execute a data-modifying statement. |
| `meta` | Display metadata for all tables. |
| `meta <table>` | Display metadata for a specific table. A trailing `;` is accepted. |
| `clear` or `cls` | Clear the terminal screen. |
| `exit` or `quit` | End the session. |

Commands are matched without regard to letter case. SQL input is accumulated until a line ends in `;`.

## Output logging and concurrent sessions

Query output is shown in the terminal and written to `output.txt`. You can start multiple independent query processes, for example one for `dev_db2` and another for `dev_sqlserver`.

**Concurrency note:** If multiple processes write to the same `output.txt`, output may interleave or be overwritten depending on the file-writing implementation. For reliable per-session logs, use separate working directories or confirm that the launcher/logger supports distinct output paths. The Java entry point shown does not itself establish how output-file synchronization works.

## Troubleshooting

- **`Failed to load JDBC libraries`**: Check the `lib` directory and driver JAR compatibility.
- **Configuration or connection name not found**: Verify the JSON file path and the exact connection key.
- **Connection test fails**: Check host, port, database name, credentials, network access, and driver-specific properties.
- **No metadata returned**: Check the selected schema and the database user's metadata permissions.
- **`java` not found**: Verify `JAVA_HOME` in `env.bat` or `env.sh`, check that its `bin` directory contains the Java executable, and confirm the launcher loads that environment script.
- **Script works only from one directory**: Check whether the launcher sets the working directory before starting Java.

## Security notes

- Do not commit `jdbc-schema.json` with real credentials or publish `output.txt` containing database results.
- Restrict file permissions on local configuration and output files.
- Prefer read-only database credentials for exploration; use write access only when required.
- Use approved TLS/SSL connection settings and credential handling for your environment.

## License

No license has been specified. Add a `LICENSE` file if you intend to define reuse and redistribution terms.
