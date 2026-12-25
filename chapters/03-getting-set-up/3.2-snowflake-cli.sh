pip install snowflake-cli
snow connection add          # prompts for account, user and auth method
snow connection test
snow sql -q "SELECT CURRENT_VERSION();"
