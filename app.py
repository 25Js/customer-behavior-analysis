import pandas as pd
df=pd.read_csv('customer_shopping_behavior.csv')
df['Review Rating']=df.groupby('Category')['Review Rating'].transform(lambda x: x.fillna(x.median()))
print(df.isnull().sum())

df.columns=df.columns.str.lower().str.replace(' ','_')
df=df.rename(columns={'purchase_amount(usd)':'purchase_amount'})
print(df.columns)
labels=['young adult','adult','senior','teen']
df['aged_group']=pd.qcut(df['age'],q=4,labels=labels)

print(df[['age','aged_group']].head())
frequencymatching={
    'Fortnight':14,
    'Monthly':30,
    'Weekly':7,
    'Bi-Weekly':15,
     'Daily':1
}


import mysql.connector
from mysql.connector import Error

try:
    connection = mysql.connector.connect(
        host="localhost", 
        port=3306,        
        user="root",     
        password="123456789",
        database="onlineshopping"  
    )
    
    if connection.is_connected():
      
        cursor = connection.cursor()
        
      
        cursor.execute("SELECT DATABASE();")
        
   
        record = cursor.fetchone()
        print("You're connected to database:", record)

except Error as e:
    print("Error while connecting to MySQL:", e)

finally:
    if 'connection' in locals() and connection.is_connected():
        cursor.close()
        connection.close()
        print("MySQL connection is closed")

from sqlalchemy import create_engine
# Create SQLAlchemy engine
engine = create_engine('mysql+mysqlconnector://root:123456789@localhost:3306/onlineshopping')

table="customer_behavior"
df.to_sql(name=table, con=engine, if_exists='replace', index=False)

print(pd.read_sql(f"SELECT * FROM {table} LIMIT 5;", con=engine))






