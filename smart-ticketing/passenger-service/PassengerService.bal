import ballerina/http;
import ballerina/kafka;
import ballerina/mongodb;
import ballerina/log;
import ballerina/time;

endpoint http:Listener listener { port: 8081 };

kafka:Producer ticketProducer = check new({
    topic: "ticket.requests",
    bootstrapServers: "kafka:9092"
});

mongodb:Client mongoClient = check new ("mongodb://mongo:27017", "smart_ticketing");

service /passenger on listener {

    resource function post register(http:Caller caller, http:Request req) returns error? {
        json user = check req.getJsonPayload();
        check mongoClient->insert("users", user);
        check caller->respond({"status":"USER_REGISTERED"});
    }

    resource function post buyTicket(http:Caller caller, http:Request req) returns error? {
        json ticket = check req.getJsonPayload();
        ticket.status = "CREATED";
        ticket.purchase_time = time:currentTime().toString();
        check mongoClient->insert("tickets", ticket);
        check ticketProducer->publish(ticket);
        check caller->respond({"status":"TICKET_REQUEST_SENT"});
    }
}
