import ballerina/kafka;
import ballerina/mongodb;
import ballerina/log;

kafka:Consumer ticketConsumer = check new({
    topicList: ["ticket.requests"],
    groupId: "ticketing-group",
    bootstrapServers: "kafka:9092"
});

kafka:Producer paymentProducer = check new({
    topic: "payments.processed",
    bootstrapServers: "kafka:9092"
});

mongodb:Client mongoClient = check new ("mongodb://mongo:27017", "smart_ticketing");

service function init() {
    check ticketConsumer->subscribe();
    while true {
        var msg = ticketConsumer->next();
        if (msg is json) {
            log:printInfo("Ticketing received: " + msg.toString());
            // Update ticket status in DB
            check mongoClient->update("tickets", {"_id": msg._id}, {"$set": {"status":"PAYMENT_PENDING"}});
            check paymentProducer->publish(msg);
        }
    }
}
