CREATE
    (j:Person {name: 'Jane'}),
    (t:Person {name: 'Tom'}),
    (p:Person {name: 'Patty'});

MATCH (j:Person {name: 'Jane'}),
      (iw:Wine {style: 'ice wine'})
CREATE (j)-[:LIKES]->(iw);

MATCH (t:Person {name: 'Tom'}),
      (m:Publication {name: 'Wine Expert Monthly'})
CREATE (t)-[:TRUSTS]->(m);

MATCH (patty:Person {name: 'Patty'}),
      (tom:Person {name: 'Tom'})
CREATE (patty)-[:FRIEND]->(tom);

MATCH (patty:Person {name: 'Patty'}),
      (jane:Person {name: 'Jane'})
CREATE (patty)-[:FRIEND]->(jane);

MATCH (person:Person {name: 'Jane'})--(related)
RETURN
    person.name AS personName,
    labels(related) AS nodeType,
    related.name AS relatedName;

MATCH (p:Person {name: 'Patty'})
      -[:FRIEND]-
      (f)
      -[:FRIEND]-
      (ff)
WHERE ff.name <> 'Patty'
RETURN DISTINCT ff.name AS FriendOfFriend;