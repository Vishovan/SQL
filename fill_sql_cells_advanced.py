#!/usr/bin/env python3
"""
Расширенный скрипт для автоматического заполнения ячеек SQL-запросов в Jupyter ноутбуке.
"""

import json
import sys
from pathlib import Path

def fill_sql_notebook_cells(notebook_path):
    """
    Заполняет ячейки SQL-запросов в ноутбуке с проверкой на существующий код
    """
    # Читаем содержимое ноутбука
    with open(notebook_path, 'r', encoding='utf-8') as f:
        nb = json.load(f)
    
    # Определяем, какие ячейки нужно заполнить
    # Эти номера соответствуют ячейкам с %%sql_query
    sql_cells_config = {
        # Задача 7: Простой запрос
        662: "SELECT 1;",
        
        # Задача 8: Базовый SELECT
        745: "SELECT current_schema();",
        
        # Задача 9: Сравнение типов данных
        766: "SELECT '1'::numeric, 1::double precision;",
        
        # Задача 10: Работа с датами
        811: "SELECT date '2023-01-01';",
        
        # Задача 11: Функции в SELECT
        863: "SELECT now();",
        
        # Задача 12: Строковые функции
        884: "SELECT length('Hello World');",
        
        # Задача 13: Агрегатные функции
        940: "SELECT count(*) FROM pg_tables WHERE schemaname = 'public';",
        
        # Задача 14: Базовые операции
        962: "SELECT 1 + 1;"
    }
    
    filled_cells = []
    
    # Заполняем ячейки
    for cell_index, sql_code in sql_cells_config.items():
        if cell_index < len(nb['cells']):
            cell = nb['cells'][cell_index]
            
            # Проверяем, пустая ли ячейка или содержит ли она только заголовок
            source = ''.join(cell.get('source', []))
            if not source.strip() or 'Задача' in source:
                # Заполняем ячейку SQL-запросом
                cell['source'] = [sql_code]
                filled_cells.append(cell_index)
                print(f"Заполнена ячейка #{cell_index}")
    
    # Сохраняем обновленный ноутбук
    with open(notebook_path, 'w', encoding='utf-8') as f:
        json.dump(nb, f, ensure_ascii=False, indent=2)
    
    print(f"\nЗаполнены ячейки: {filled_cells}")
    print("Ноутбук успешно обновлен!")

def show_notebook_structure(notebook_path):
    """
    Показывает структуру ноутбука для диагностики
    """
    with open(notebook_path, 'r', encoding='utf-8') as f:
        nb = json.load(f)
    
    print("Структура ноутбука:")
    print("=" * 50)
    
    for i, cell in enumerate(nb['cells'][:20]):  # Показываем первые 20 ячеек
        cell_type = cell.get('cell_type', 'unknown')
        source_preview = ''.join(cell.get('source', [])[:30]) + "..." if len(''.join(cell.get('source', []))) > 30 else ''.join(cell.get('source', []))
        
        print(f"Ячейка #{i} ({cell_type}): {repr(source_preview)}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Использование:")
        print("python3 fill_sql_cells_advanced.py <путь_к_ноутбуку> [show_structure]")
        sys.exit(1)
    
    notebook_path = sys.argv[1]
    
    if len(sys.argv) > 2 and sys.argv[2] == "show_structure":
        show_notebook_structure(notebook_path)
    else:
        fill_sql_notebook_cells(notebook_path)