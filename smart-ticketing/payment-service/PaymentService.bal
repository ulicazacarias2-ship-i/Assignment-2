import ballerina/kafka;
import ballerina/mongodb;
import ballerina/log;

kafka:Consumer paymentConsumer = check new({
    topicList: ["payments.processed"],
    groupId: "payment-group",
    bootstrapServers: "kafka:9092"
});

kafka:Producer ticketUpdateProducer = check new({
    topic: "ticket.status",
    bootstrapServers: "kafka:9092"
});

mongodb:Client mongoClient = check new ("mongodb://mongo:27017", "smart_ticketing");

service function init() {
    check paymentConsumer->subscribe();
    while true {
        var msg = paymentConsumer->next();
        if (msg is json) {
            log:printInfo("PaymentService processing: " + msg.toString());
            msg.status = "PAID";
            // Update ticket status in DB
            check mongoClient->update("tickets", {"_id": msg._id}, {"$set": {"status":"PAID"}});
            check ticketUpdateProducer->publish(msg);
        }
    }
}
