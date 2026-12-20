"""Скачивает данные A/B-теста в папку data/ (~19 МБ)."""
from pathlib import Path
from urllib.request import urlretrieve

# копия учебного датасета Udacity «Analyze A/B Test Results» на GitHub
BASE = 'https://raw.githubusercontent.com/hwangmpaula/Analyze-A-B-Test-Results/hwangmpaula-patch-1/'
FILES = ['ab_data.csv', 'countries.csv']

out = Path(__file__).parent / 'data'
out.mkdir(exist_ok=True)
for fname in FILES:
    if not (out / fname).exists():
        print('скачиваю', fname)
        urlretrieve(BASE + fname, out / fname)
print('готово')
