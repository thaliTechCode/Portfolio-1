import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

# 1. Configurações de conexão com o seu MySQL
url_conexao = URL.create(
    drivername="mysql+pymysql",
    username="root",
    password="Thal@2006",  # Coloque a senha do seu MySQL Workbench
    host="localhost",
    port=3306,
    database="meu_banco_de_dados",
)

engine = create_engine(url_conexao)

# 2. Caminho da pasta onde estão os arquivos .csv
pasta_csv = Path(r"C:\Users\thali\Downloads\archive (1)")

# 3. Percorre todos os arquivos .csv da pasta e envia para o MySQL
for arquivo in pasta_csv.glob("*.csv"):
    # Usa o nome do arquivo (sem .csv) como nome da tabela em minúsculo
    nome_tabela = arquivo.stem.lower()
    print(f"Importando {arquivo.name} -> tabela '{nome_tabela}'...")

    # Lê o CSV (se der erro de separador, mude sep="," para sep=";")
    df = pd.read_csv(arquivo, sep=",", encoding="utf-8")

    # Envia para o MySQL em blocos de 1000 linhas para não travar a memória
    df.to_sql(
        name=nome_tabela,
        con=engine,
        if_exists="replace",  # Substitui a tabela se ela já existir
        index=False,          # Não cria coluna extra para o índice do pandas
        chunksize=1000,
    )

print("Importação concluída com sucesso!")
