CREATE
    (kevin:Actor {name: 'Kevin Bacon'}),
    (firstActor:Actor {name: 'Actor One'}),
    (secondActor:Actor {name: 'Actor Two'}),
    (filmA:Movie {title: 'Movie One'}),
    (filmB:Movie {title: 'Movie Two'});

CREATE
    (kevin)-[:ACTED_IN]->(filmA),
    (firstActor)-[:ACTED_IN]->(filmA),
    (firstActor)-[:ACTED_IN]->(filmB),
    (secondActor)-[:ACTED_IN]->(filmB);

MATCH (fromActor:Actor {name: 'Actor Two'}),
      (toActor:Actor {name: 'Kevin Bacon'})
MATCH path = shortestPath((fromActor)-[*..15]-(toActor))
RETURN
    path AS shortestConnection,
    length(path) AS stepsCount;