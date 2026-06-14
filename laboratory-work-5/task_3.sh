#!/bin/bash

echo -e "\n=== Backup demonstration ==="

echo "Имитация остановки экземпляра Neo4j перед созданием дампа"

echo -e "\nСоздание резервной копии базы"

echo "Команда:"
echo "neo4j-admin database dump neo4j --to-path=/data/backups"
echo "Файл дампа будет сохранён в каталоге /data/backups"

echo -e "\n=== Restore demonstration ==="

echo "Восстановление из ранее созданного дампа:"
echo "neo4j-admin database load neo4j --from-path=/data/backups --overwrite-destination=true"

echo -e "\n=== High Availability overview ==="

echo "Для организации высокой доступности в Neo4j используется Causal Clustering (Enterprise Edition)."
echo
echo "Основные компоненты кластера:"
echo "- Core Nodes: принимают операции записи, поддерживают консенсус через алгоритм Raft."
echo "- Read Replicas: получают изменения от Core Nodes и масштабируют нагрузку на чтение."
echo
echo "Пример параметров конфигурации:"
echo "server.cluster.system_database_mode=PRIMARY"
echo "server.cluster.initial_discovery_members=node1:5000,node2:5000,node3:5000"
echo
echo "При недоступности текущего лидера кластер автоматически выбирает нового лидера и продолжает работу."