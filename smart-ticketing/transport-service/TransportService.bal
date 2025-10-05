import ballerina/http;
import ballerina/kafka;
import ballerina/mongodb;
import ballerina/log;

endpoint http:Listener listener { port: 8083 };

kafka:Producer scheduleProducer = check new({
    topic: "schedule.updates",
    bootstrapServers: "kafka:9092"
});

mongodb:Client mongoClient = check new ("mongodb://mongo:27017", "smart_ticketing");

service /transport on listener {
    resource function post addTrip(http:Caller caller, http:Request req) returns error? {
        json trip = check req.getJsonPayload();
        check mongoClient->insert("trips", trip);
        check caller->respond({"status":"TRIP_ADDED"});
    }

    resource function post updateSchedule(http:Caller caller, http:Request req) returns error? {
        json update = check req.getJsonPayload();
        check scheduleProducer->publish(update);
        check caller->respond({"status":"SCHEDULE_UPDATED"});
    }
}
