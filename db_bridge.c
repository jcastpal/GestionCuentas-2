#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "libpq-fe.h"
#include "db_bridge.h"

static PGconn *conn;

// SECURITY WARNING: Hardcoding credentials is a significant security risk.
// It is strongly recommended to use environment variables or a secure
// configuration file to store the database password.
// IMPORTANT: Change 'your_password' to your actual PostgreSQL password.
const char *conninfo = "dbname=bank user=postgres password=your_password host=localhost port=5432";

int db_connect() {
    conn = PQconnectdb(conninfo);

    // Check if the connection pointer is null (e.g., out of memory)
    if (conn == NULL) {
        fprintf(stderr, "Failed to create a database connection object.\n");
        return -1;
    }

    if (PQstatus(conn) != CONNECTION_OK) {
        fprintf(stderr, "Connection to database failed: %s\n", PQerrorMessage(conn));
        PQfinish(conn);
        return -1;
    }
    // Connection successful
    return 0;
}

void db_disconnect() {
    if (conn != NULL) {
        PQfinish(conn);
    }
}

int fetch_account(const char* account_number, char* customer_name, double* balance) {
    const char *query = "SELECT customer_name, balance FROM accounts WHERE account_number = $1";
    PGresult *res;

    res = PQexecParams(conn, query, 1, NULL, &account_number, NULL, NULL, 0);

    if (PQresultStatus(res) != PGRES_TUPLES_OK) {
        fprintf(stderr, "SELECT failed: %s\n", PQerrorMessage(conn));
        PQclear(res);
        return -1; // Error
    }

    if (PQntuples(res) == 1) {
        // Account found, populate output parameters
        strncpy(customer_name, PQgetvalue(res, 0, 0), 99);
        customer_name[99] = '\0'; // Ensure null termination
        *balance = atof(PQgetvalue(res, 0, 1));
        PQclear(res);
        return 0; // Found
    } else {
        // Account not found
        PQclear(res);
        return 1; // Not Found
    }
}

int create_account(const char* account_number, const char* customer_name, double balance) {
    const char *query = "INSERT INTO accounts (account_number, customer_name, balance) VALUES ($1, $2, $3)";
    PGresult *res;
    char balance_str[32];
    sprintf(balance_str, "%.2f", balance);

    const char *paramValues[] = {account_number, customer_name, balance_str};

    res = PQexecParams(conn, query, 3, NULL, paramValues, NULL, NULL, 0);

    if (PQresultStatus(res) != PGRES_COMMAND_OK) {
        fprintf(stderr, "INSERT failed: %s\n", PQerrorMessage(conn));
        PQclear(res);
        return -1; // Error
    }

    PQclear(res);
    return 0; // Success
}

int update_balance(const char* account_number, double new_balance) {
    const char *query = "UPDATE accounts SET balance = $1 WHERE account_number = $2";
    PGresult *res;
    char balance_str[32];
    sprintf(balance_str, "%.2f", new_balance);

    const char *paramValues[] = {balance_str, account_number};

    res = PQexecParams(conn, query, 2, NULL, paramValues, NULL, NULL, 0);

    if (PQresultStatus(res) != PGRES_COMMAND_OK) {
        fprintf(stderr, "UPDATE failed: %s\n", PQerrorMessage(conn));
        PQclear(res);
        return -1; // Error
    }

    // Check if any row was actually updated
    if (atoi(PQcmdTuples(res)) == 0) {
        PQclear(res);
        return 1; // Not Found
    }

    PQclear(res);
    return 0; // Success
}

