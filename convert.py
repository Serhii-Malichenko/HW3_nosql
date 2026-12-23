
import csv
from pathlib import Path

# Path to original MovieLens 1M dataset
SOURCE_DIR = Path(r"D:\Neoversity_Edu\NoSQL\ml-1m\ml-1m")

# Output directory inside the project
OUTPUT_DIR = Path(__file__).parent / "import"
OUTPUT_DIR.mkdir(exist_ok=True)


def convert_file(source_name, output_name, headers, columns_count=None):
    source_path = SOURCE_DIR / source_name
    output_path = OUTPUT_DIR / output_name

    rows_written = 0

    with source_path.open("r", encoding="latin-1") as source, \
            output_path.open("w", encoding="utf-8", newline="") as output:

        writer = csv.writer(output)
        writer.writerow(headers)

        for line in source:
            parts = line.rstrip("\r\n").split("::")

            if columns_count is not None:
                parts = parts[:columns_count]

            writer.writerow(parts)
            rows_written += 1

    print(f"{output_name}: {rows_written:,} rows")


def main():
    convert_file(
        "movies.dat",
        "movies.csv",
        ["movieId", "title", "genres"]
    )

    convert_file(
        "users.dat",
        "users.csv",
        ["userId", "gender", "age", "occupation"],
        columns_count=4
    )

    convert_file(
        "ratings.dat",
        "ratings.csv",
        ["userId", "movieId", "rating", "timestamp"]
    )

    print("\nConversion completed successfully.")


if __name__ == "__main__":
    main()
