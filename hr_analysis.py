"""
HR Analytics - Exploratory Data Analysis & Attrition Insights
Run: python hr_analysis.py
Outputs: prints key insights to console + saves charts to /charts folder
"""

import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import os

sns.set_style('whitegrid')
os.makedirs('charts', exist_ok=True)

df = pd.read_csv('HR_Employee_Data.csv')

print("=" * 60)
print("HR ANALYTICS - DATA OVERVIEW")
print("=" * 60)
print(f"Total Employees: {len(df)}")
print(f"Columns: {list(df.columns)}")
print(df.describe(include='all').T[['count', 'unique', 'top', 'freq']].head(10))

# ---------------------------------------------------------------
# 1. Overall attrition rate
# ---------------------------------------------------------------
attrition_rate = (df['Attrition'] == 'Yes').mean()
print(f"\nOverall Attrition Rate: {attrition_rate:.1%}")

# ---------------------------------------------------------------
# 2. Attrition by Department
# ---------------------------------------------------------------
dept_attrition = df.groupby('Department')['Attrition'].apply(lambda x: (x == 'Yes').mean()).sort_values(ascending=False)
print("\nAttrition Rate by Department:")
print(dept_attrition.round(3))

plt.figure(figsize=(8, 5))
dept_attrition.plot(kind='bar', color='#2E75B6')
plt.title('Attrition Rate by Department')
plt.ylabel('Attrition Rate')
plt.xticks(rotation=30, ha='right')
plt.tight_layout()
plt.savefig('charts/attrition_by_department.png', dpi=120)
plt.close()

# ---------------------------------------------------------------
# 3. Attrition by OverTime
# ---------------------------------------------------------------
ot_attrition = df.groupby('OverTime')['Attrition'].apply(lambda x: (x == 'Yes').mean())
print("\nAttrition Rate by OverTime:")
print(ot_attrition.round(3))

plt.figure(figsize=(5, 5))
ot_attrition.plot(kind='bar', color=['#F8696B', '#63BE7B'])
plt.title('Attrition Rate: OverTime vs No OverTime')
plt.ylabel('Attrition Rate')
plt.xticks(rotation=0)
plt.tight_layout()
plt.savefig('charts/attrition_by_overtime.png', dpi=120)
plt.close()

# ---------------------------------------------------------------
# 4. Income distribution by department
# ---------------------------------------------------------------
plt.figure(figsize=(9, 5))
sns.boxplot(data=df, x='Department', y='MonthlyIncome', palette='Blues')
plt.title('Monthly Income Distribution by Department')
plt.xticks(rotation=30, ha='right')
plt.tight_layout()
plt.savefig('charts/income_by_department.png', dpi=120)
plt.close()

# ---------------------------------------------------------------
# 5. Age vs Attrition
# ---------------------------------------------------------------
plt.figure(figsize=(8, 5))
sns.histplot(data=df, x='Age', hue='Attrition', multiple='stack', bins=20, palette=['#63BE7B', '#F8696B'])
plt.title('Age Distribution by Attrition')
plt.tight_layout()
plt.savefig('charts/age_vs_attrition.png', dpi=120)
plt.close()

# ---------------------------------------------------------------
# 6. Correlation heatmap (numeric columns)
# ---------------------------------------------------------------
numeric_cols = df.select_dtypes(include='number').columns
plt.figure(figsize=(11, 9))
sns.heatmap(df[numeric_cols].corr(), cmap='coolwarm', center=0, annot=False)
plt.title('Correlation Heatmap - Numeric Features')
plt.tight_layout()
plt.savefig('charts/correlation_heatmap.png', dpi=120)
plt.close()

# ---------------------------------------------------------------
# 7. Job satisfaction vs attrition
# ---------------------------------------------------------------
js_attrition = df.groupby('JobSatisfaction')['Attrition'].apply(lambda x: (x == 'Yes').mean())
print("\nAttrition Rate by Job Satisfaction Level:")
print(js_attrition.round(3))

print("\nCharts saved to ./charts/")
print("Done.")

