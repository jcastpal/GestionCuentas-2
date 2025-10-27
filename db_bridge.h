#ifndef DB_BRIDGE_H
#define DB_BRIDGE_H

// Establishes a connection to the PostgreSQL database.
// Returns 0 on success, -1 on failure.
int db_connect();

// Closes the database connection.
void db_disconnect();

// Fetches an account by its number.
// account_number: input, the account number to find.
// customer_name: output, buffer to store the customer's name.
// balance: output, pointer to a double to store the balance.
// Returns 0 if found, 1 if not found, -1 on error.
int fetch_account(const char* account_number, char* customer_name, double* balance);

// Creates a new account.
// account_number: input, the new account number.
// customer_name: input, the customer's name.
// balance: input, the initial balance.
// Returns 0 on success, -1 on error.
int create_account(const char* account_number, const char* customer_name, double balance);

// Updates the balance of an existing account.
// account_number: input, the account to update.
// new_balance: input, the new balance.
// Returns 0 on success, -1 on error.
int update_balance(const char* account_number, double new_balance);

#endif // DB_BRIDGE_H
