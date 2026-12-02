#!/usr/bin/env python
# coding: utf-8

import pandas as pd

df = pd.read_csv('mafia_pointmap.csv')
df.head()


color1 = [0, 97, 0]
color2 = [86, 145, 0]
color3 = [164, 196, 0]
color4 = [255, 255, 0]
color5 = [254, 187, 0]
color6 = [255, 119, 0]
color7 = [255, 38, 1]



df['distcolor_1'] = ((df.Dugato20_1 - color1[0])**2 + (df.Dugato20_2 - color1[1])**2 + (df.Dugato20_3 - color1[2])**2)**0.5
df['distcolor_2'] = ((df.Dugato20_1 - color2[0])**2 + (df.Dugato20_2 - color2[1])**2 + (df.Dugato20_3 - color2[2])**2)**0.5
df['distcolor_3'] = ((df.Dugato20_1 - color3[0])**2 + (df.Dugato20_2 - color3[1])**2 + (df.Dugato20_3 - color3[2])**2)**0.5
df['distcolor_4'] = ((df.Dugato20_1 - color4[0])**2 + (df.Dugato20_2 - color4[1])**2 + (df.Dugato20_3 - color4[2])**2)**0.5
df['distcolor_5'] = ((df.Dugato20_1 - color5[0])**2 + (df.Dugato20_2 - color5[1])**2 + (df.Dugato20_3 - color5[2])**2)**0.5
df['distcolor_6'] = ((df.Dugato20_1 - color6[0])**2 + (df.Dugato20_2 - color6[1])**2 + (df.Dugato20_3 - color6[2])**2)**0.5
df['distcolor_7'] = ((df.Dugato20_1 - color7[0])**2 + (df.Dugato20_2 - color7[1])**2 + (df.Dugato20_3 - color7[2])**2)**0.5

colorvars = [x for x in df.columns if x.startswith('distcolor')]

df['min_dist'] = df[colorvars].min(axis=1)
df.index.name = 'rownum'

extract = df[colorvars]
extract.columns = extract.columns.str.split('_', expand=True)
extract = extract.stack()

extract = extract.join(df.min_dist)
extract.index.names = ['rownum', 'colornum']
extract = extract[extract.distcolor==extract.min_dist]
extract = extract.reset_index('colornum')
extract = extract['colornum']


df = df.join(extract)
df.colornum.value_counts().sort_index()

df.to_csv('mafia_pointmap_class.csv')

