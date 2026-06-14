// Задание 3: Найдите все города в радиусе 50 миль от центра Лондона.

const cityDb = db.getSiblingDB("city");

cityDb.cities.drop();

cityDb.cities.createIndex({
    location: "2d"
});

cityDb.cities.insertMany([
    {
        name: "Moscow",
        location: [55.7558, 37.6173]
    },
    {
        name: "London",
        location: [51.5074, -0.1278]
    },
    {
        name: "Watford",
        location: [51.6565, -0.3903]
    },
    {
        name: "Brighton",
        location: [50.8225, -0.1372]
    }
]);

const londonCoordinates = [51.5074, -0.1278];
const radiusInMiles = 0.72;

cityDb.cities.find({
    location: {
        $geoWithin: {
            $center: [londonCoordinates, radiusInMiles]
        }
    }
}).forEach(city => printjson(city));