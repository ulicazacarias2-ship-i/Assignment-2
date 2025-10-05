import ballerina/http;
import ballerina/mongodb;

endpoint http:Listener listener { port: 8084 };

mongodb:Client mongoClient = check new ("mongodb://mongo:27017", "smart_ticketing");

service /admin on listener {
    resource function get report(http:Caller caller, http:Request req) returns error? {
        var tickets = mongoClient->find("tickets", {});
        var trips = mongoClient->find("trips", {});
        json report = {
            totalTickets: tickets is json[] ? tickets.length() : 0,
            totalTrips: trips is json[] ? trips.length() : 0
        };
        check caller->respond(report);
    }
}
