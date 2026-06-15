import pandas as pd

# Daten einlesen. Ich nehme an, die Daten sind in einer Datei namens 'daten.csv'.
# Wenn die Daten als String vorliegen, können Sie auch `pd.read_csv(pd.compat.StringIO(daten), sep=';')` verwenden.
df = pd.read_csv('/Users/joelhirschi/Library/CloudStorage/OneDrive-HochschuleLuzern/Sustainable Analytics/14549_4236_2023-08-28_15-35-30/2091_Abfluss_Tagesmaxima_1980-01-01_2022-12-31.csv', sep=';')

# Entferne alle unerwünschten Leerzeichen in den Spaltennamen
df.columns = df.columns.str.strip()

# Entferne alle unerwünschten Leerzeichen in den Daten
df = df.applymap(lambda x: x.strip() if isinstance(x, str) else x)

# Umformatierung der Zeitstempel für eine bessere Analyse
df['Zeitstempel'] = pd.to_datetime(df['Zeitstempel'])
df['Zeitpunkt_des_Auftretens'] = pd.to_datetime(df['Zeitpunkt_des_Auftretens'])

# optional: Filterung der Spalten, die Sie wirklich benötigen
# df = df[['Stationsname', 'Stationsnummer', 'Parameter', 'Zeitreihe', 'Parametereinheit', 'Gewässer', 'Zeitstempel', 'Zeitpunkt_des_Auftretens', 'Wert', 'Freigabestatus']]

# optional: Benennung der Spalten neu für mehr Klarheit
# df.rename(columns={
#     'Stationsname': 'Station_Name',
#     'Stationsnummer': 'Station_Number',
#     'Zeitreihe': 'Time_Series',
#     'Parametereinheit': 'Parameter_Unit',
#     'Gewässer': 'Water_Body',
#     'Zeitstempel': 'Timestamp',
#     'Zeitpunkt_des_Auftretens': 'Occurrence_Time',
#     'Wert': 'Value',
#     'Freigabestatus': 'Approval_Status'
# }, inplace=True)

# Daten anzeigen
print(df.head())
