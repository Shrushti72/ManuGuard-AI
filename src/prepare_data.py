import csv
from pathlib import Path

source = Path("data/ai4i2020.csv")
destination = Path("data/manufacturing_clean.csv")

columns = [
    "udi",
    "product_id",
    "product_type",
    "air_temperature_k",
    "process_temperature_k",
    "rotational_speed_rpm",
    "torque_nm",
    "tool_wear_min",
    "machine_failure",
    "twf",
    "hdf",
    "pwf",
    "osf",
    "rnf"
]

with source.open(newline="") as infile, \
     destination.open("w", newline="") as outfile:

    reader = csv.reader(infile)
    writer = csv.writer(outfile)

    next(reader)
    writer.writerow(columns)

    count = 0
    for row in reader:
        if len(row) != len(columns):
            raise ValueError(f"Invalid row: {row}")
        writer.writerow(row)
        count += 1

print(f"Successfully prepared {count} records")
print(f"Output file: {destination}")
