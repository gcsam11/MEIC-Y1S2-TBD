
import sys
import subprocess

def copy2clip(txt):
    process = subprocess.Popen(
        'clip', env={'LANG': 'en_US.UTF-8'}, stdin=subprocess.PIPE)
    process.communicate(txt.encode('utf-8'))

QUERY_NAMES = (
    '1a1', '1a2', '1b', '1c',
    '2a', '2b', '2c', '2d',
    '3',
    '4a1', '4a2', '4b1', '4b2', '4c1', '4c2',
    '5a', '5b',
)

QUERY_TABLE_LETTERS = ('X', 'Y', 'Z', '.')

def print_usage(error_msg=None):
    if error_msg: print(f"[ERROR]: {error_msg}")
    print("Usage:\npython get_queries.py <query-name> [<query-table-letter>]")
    print("Query Names:", " ".join(QUERY_NAMES))
    print("Query Table Letters:", " ".join(QUERY_TABLE_LETTERS))

def main():
    if (len(sys.argv) < 2):
        print_usage()
        return
    query_name = sys.argv[1]
    if query_name not in QUERY_NAMES:
        print_usage(f"{query_name} doesn't exist.")
        return

    query_table_letter = None
    if query_name[0] not in ('4', '5'):
        if (len(sys.argv) < 3):
            print_usage(f"Questions 1, 2 and 3 require a Table Letter")
            return
        query_table_letter = sys.argv[2].upper()
        if query_table_letter not in QUERY_TABLE_LETTERS:
            print_usage(f"{query_table_letter} table letter doesn't exist.")
            return
    
    with open("queries.md", encoding="utf8") as f:
        content = f.read()

    queries_raw = [c.split("```")[0] for c in content.split("```sql\n")][1:]

    queries = {
        name: raw if query_table_letter is None
            else raw.replace('$', query_table_letter if query_table_letter != '.' else '')
        for name, raw in zip(QUERY_NAMES, queries_raw)
    }

    final_query = queries[query_name]
    copy2clip(final_query)
    print(final_query)
    print("Query Copied to Clipboard!")

if __name__ == "__main__":
    main()
