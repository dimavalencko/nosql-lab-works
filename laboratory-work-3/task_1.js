// Задание 1: Вывести JSON-документ { "hello": "world" }

printjson({
    hello: "world"
});
printjson({ "hello": "world" });

// Задание 2: Поиск города по регистронезависимому шаблону 'new'
db.towns.insertMany([
    {
        name: "Dublin",
        population: 49193,
        famousFor: [
            "Dublin Irish Festival",
            "PGA Memorial Tournament",
            "Bridge Street District"
        ],
        mayor: {
            name: "Jane Fox"
        }
    },
    {
        name: "New York",
        population: 22200000,
        famousFor: ["subway", "food"],
        mayor: {
            name: "Bill de Blasio"
        }
    },
    {
        name: "New Albany",
        population: 11770,
        famousFor: ["Shipbuilding"],
        mayor: {
            name: "Sloan Spalding"
        }
    },
    {
        name: "Portland",
        population: 582000,
        famousFor: ["beer", "food", "Portlandia"],
        mayor: {
            name: "Ted Wheeler"
        }
    }
]);

db.towns.find({
    name: {
        $regex: "new",
        $options: "i"
    }
}).forEach(doc => printjson(doc));

db.towns.find({
    name: /e/,
    famousFor: {
        $in: ["food", "beer"]
    }
}).forEach(doc => printjson(doc));

const blogDb = db.getSiblingDB("blogger");

blogDb.articles.insertOne({
    author: "Vladislav Zlobin",
    email: "vlad@example.com",
    date: new Date(),
    text: "Изучение MongoDB на практике."
});

printjson(blogDb.articles.findOne({
    author: "Vladislav Zlobin"
}));

blogDb.articles.updateOne(
    {
        author: "Vladislav Zlobin"
    },
    {
        $push: {
            comments: {
                author: "Vladislav Zlobin",
                text: "Комментарий добавлен для проверки работы вложенных документов."
            }
        }
    }
);

printjson(blogDb.articles.findOne({
    author: "Vladislav Zlobin"
}));

print("Скрипт успешно завершён");