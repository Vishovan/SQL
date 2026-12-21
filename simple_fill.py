#!/usr/bin/env python3
"""
Простой скрипт для заполнения ячеек SQL-запросов в Jupyter ноутбуке.
"""

import json
import sys

def main():
    if len(sys.argv) != 2:
        print("Использование: python3 simple_fill.py <путь_к_ноутбуку>")
        sys.exit(1)
    
    notebook_path = sys.argv[1]
    
    # Читаем содержимое ноутбука
    with open(notebook_path, 'r', encoding='utf-8') as f:
        nb = json.load(f)
    
    # Определяем, какие ячейки нужно заполнить (согласно анализу)
    # Эти номера соответствуют позициям ячеек в JSON
    sql_cells_config = {
        662: "SELECT 1;",
        745: "SELECT current_schema();",
        766: "SELECT '1'::numeric, 1::double precision;",
        811: "SELECT date '2023-01-01';",
        863: "SELECT now();",
        884: "SELECT length('Hello World');",
        940: "SELECT count(*) FROM pg_tables WHERE schemaname = 'public';",
        962: "SELECT 1 + 1;"
    }
    
    filled_cells = []
    
    # Заполняем ячейки
    for cell_index, sql_code in sql_cells_config.items():
        if cell_index < len(nb['cells']):
            cell = nb['cells'][cell_index]
            
            # Проверяем, пустая ли ячейка или содержит только заголовок
            source = ''.join(cell.get('source', []))
            
            # Если ячейка пустая или содержит только заголовок (без SQL)
            if not source.strip() or ('cell_7_1' in source or 'cell_8_1' in source or 'cell_9_1' in source 
                                     or 'cell_10_1' in source or 'cell_11_1' in source or 'cell_12_1' in source
                                     or 'cell_13_1' in source or 'cell_14_1' in source):
                # Заполняем ячейку SQL-запросом
                cell['source'] = [sql_code]
                filled_cells.append(cell_index)
                print(f"Заполнена ячейка #{cell_index}")
        else:
            print(f"Предупреждение: Ячейка #{cell_index} вне диапазона")
    
    # Сохраняем обновленный ноутбук
    with open(notebook_path, 'w', encoding='utf-8') as f:
        json.dump(nb, f, ensure_ascii=False, indent=2)
    
    print(f"\nЗаполнены ячейки: {filled_cells}")
    print("Ноутбук успешно обновлен!")

if __name__ == "__main__":
    main()