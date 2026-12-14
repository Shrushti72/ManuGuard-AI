"""Run from the project root with python tests/validate_project.py."""
import ast
import csv
import json
import math
import re
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
FIELDS = "udi product_id product_type air_temperature_k process_temperature_k rotational_speed_rpm torque_nm tool_wear_min machine_failure twf hdf pwf osf rnf".split()
FEATURES = FIELDS[2:8] + ["temperature_difference_k", "mechanical_power_w", "tool_wear_torque"]

def sql(i):
    paths = list((ROOT / "sql").glob(f"{i:02}_*.sql"))
    if len(paths) != 1:
        raise ValueError(f"Expected one SQL file for stage {i}, found {paths}")
    return paths[0].read_text(encoding="utf-8")

class ManuGuard(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with (DATA / "manufacturing.csv").open(encoding="utf-8-sig", newline="") as f:
            cls.header, *cls.rows = csv.reader(f)

    def test_schema(self):
        schema = json.loads((DATA / "manufacturing_schema.json").read_text())
        self.assertEqual(self.header, FIELDS)
        self.assertEqual([f["name"] for f in schema], FIELDS)
        types = ["INTEGER","STRING","STRING","FLOAT","FLOAT","INTEGER","FLOAT"] + ["INTEGER"]*7
        self.assertEqual([f["type"] for f in schema], types)

    def test_quality(self):
        for i,row in enumerate(self.rows,2):
            self.assertTrue(len(row)==14 and all(row), i)
            self.assertIn(row[2], {"H","M","L"})
            self.assertTrue(all(math.isfinite(float(x)) and float(x)>=0 for x in row[3:8]), i)
            self.assertTrue(set(row[8:]) <= {"0","1"}, i)

    def test_population(self):
        self.assertEqual(len(self.rows), 10000)
        self.assertEqual(len({int(r[0]) for r in self.rows}),10000)
        self.assertEqual(sum(int(r[8]) for r in self.rows),339)

    def test_preparation_round_trip(self):
        with tempfile.TemporaryDirectory() as tmp:
            raw = Path(tmp)/"ai4i2020.csv"
            with raw.open("w",newline="",encoding="utf-8") as f:
                writer=csv.writer(f)
                writer.writerow("UDI,Product ID,Type,Air temperature [K],Process temperature [K],Rotational speed [rpm],Torque [Nm],Tool wear [min],Machine failure,TWF,HDF,PWF,OSF,RNF".split(","))
                writer.writerows(self.rows)
            subprocess.run([sys.executable,str(DATA/"prepare_data.py"),str(raw),"--out",tmp],check=True)
            with (Path(tmp)/"manufacturing.csv").open(newline="") as f:
                self.assertEqual(list(csv.reader(f)),[FIELDS]+self.rows)

    def test_notebook(self):
        nb=json.loads((ROOT/"notebooks/ManuGuard_AI.ipynb").read_text(encoding="utf-8"))
        self.assertEqual(nb["nbformat"],4)
        self.assertTrue(nb["cells"])
        for i,cell in enumerate(nb["cells"],1):
            if cell["cell_type"]=="code":
                lines="".join(cell["source"]).splitlines()
                ast.parse("\n".join("" if x.lstrip().startswith(("!","%")) else x for x in lines),filename=f"cell {i}")

    @unittest.skipUnless(shutil.which("bash"),"Bash unavailable")
    def test_infrastructure(self):
        for name in ("01_enable_apis_and_iam","02_load_bigquery_dataset","99_cleanup"):
            subprocess.run(["bash","-n",str(ROOT/"infra"/(name+".sh"))],check=True)

    def test_sql_contracts(self):
        for i,token in enumerate(("failure_rate_pct","FARM_FINGERPRINT","BOOSTED_TREE_CLASSIFIER","ML.EVALUATE","ML.EXPLAIN_PREDICT","ML.PREDICT","manufacturing_integrated_intelligence"),1):
            self.assertIn(token,sql(i))
            self.assertIn("{{PROJECT_ID}}.{{BQ_DATASET}}.",sql(i))

    def test_training_inputs(self):
        text=sql(3)
        selects=re.findall(r"AS\s+SELECT\s+(.*?)\s+FROM\s+`[^`]+\.manufacturing_train`",text,re.S)
        self.assertEqual(len(selects),2)
        for fields in selects:
            self.assertCountEqual([x.strip() for x in fields.split(",")], FEATURES+["machine_failure"])
        for setting in ("AUTO_CLASS_WEIGHTS = TRUE","DATA_SPLIT_METHOD = 'NO_SPLIT'","INPUT_LABEL_COLS = ['machine_failure']"):
            self.assertEqual(text.count(setting),2)
        self.assertIn("LOGISTIC_REG",text)

    def test_split_and_physics(self):
        # Test the SQL partition logic with a local ordering stub. No BigQuery hash parity assumed.
        db=sqlite3.connect(":memory:")
        self.addCleanup(db.close)
        db.create_function("FARM_FINGERPRINT",1,lambda x:int(x)*7919)
        db.create_function("MOD",2,lambda a,b:a%b)
        db.execute("CREATE TABLE manufacturing ("+",".join(FIELDS)+")")
        db.executemany("INSERT INTO manufacturing VALUES ("+",".join("?"*14)+")", self.rows)
        query=sql(2).replace("{{PROJECT_ID}}.{{BQ_DATASET}}.","").replace("CREATE OR REPLACE TABLE","CREATE TABLE").replace("row_num / stratum_total","1.0 * row_num / stratum_total")
        db.executescript(query)
        groups=[]
        for part,size,failures in [("train",7999,271),("test",2001,68)]:
            rows=db.execute("SELECT * FROM manufacturing_"+part)
            self.assertEqual([x[0] for x in rows.description],["udi"]+FEATURES+["machine_failure"])
            values=rows.fetchall()
            self.assertEqual(len(values),size)
            self.assertEqual(sum(int(r[-1]) for r in values),failures)
            groups.append({r[0] for r in values})
            for r in values:
                a,b,rpm,t,w=map(float,r[2:7])
                for actual,want in zip(r[7:10],(b-a,t*rpm*math.pi/30,t*w)):
                    self.assertAlmostEqual(actual,want)
        self.assertFalse(groups[0]&groups[1])
        self.assertEqual(groups[0]|groups[1],{r[0] for r in self.rows})

    def test_risk_boundaries(self):
        expr=re.search(r"CASE\s+WHEN failure_probability.*?END AS risk_category",sql(6),re.S).group()
        db=sqlite3.connect(":memory:")
        self.addCleanup(db.close)
        for p,expected in [(0,"Low"),(.2499,"Low"),(.25,"Moderate"),(.4999,"Moderate"),(.5,"High"),(.7499,"High"),(.75,"Critical"),(1,"Critical"),(None,"Unscored")]:
            self.assertEqual(db.execute("SELECT "+expr+" FROM (SELECT ? AS failure_probability)",(p,)).fetchone()[0],expected)

    def test_docs_images(self):
        guide=ROOT/"docs/IMPLEMENTATION_GUIDE.md"
        for link in re.findall(r"!\[.*?\]\((.*?)\)",guide.read_text(encoding="utf-8")):
            if not link.startswith("https://"):
                self.assertTrue((guide.parent/link).is_file(),link)

    def test_common_secret_patterns(self):
        pattern=re.compile(r"AIza[\w-]{35}|ghp_\w{36}|ya29\.[\w-]{20,}|-----BEGIN (?:RSA |EC )?PRIVATE KEY-----")
        for path in ROOT.rglob("*"):
            if set(path.parts)&{".git",".venv","venv","node_modules"}:continue
            if path.suffix in {".sh",".py",".ipynb",".sql",".md",".json",".example"} and path.is_file():
                self.assertFalse(pattern.search(path.read_text(encoding="utf-8")),str(path))

if __name__=="__main__":
    unittest.main(verbosity=2)
