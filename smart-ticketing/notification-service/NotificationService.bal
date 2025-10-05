import ballerina/kafka;
import ballerina/log;
import ballerina/mongodb;
import ballerina/time;

kafka:Consumer notificationConsumer = check new({
    topicList: ["ticket.status", "schedule.updates"],
    groupId: "notification-group",
    bootstrapServers: "kafka:9092"
});

mongodb:Client mongoClient = check new ("mongodb://mongo:27017", "smart_ticketing");

function sendNotification(json msg) returns error? {
    json notification = {
        user_id: msg.user_id,
        type: "TICKET_UPDATE",
        message: "Ticket status: " + msg.status,
        timestamp: time:currentTime().toString()
    };
    check mongoClient->insert("notifications", notification);
    log:printInfo("Notification sent: " + notification.toString());
}

service function init() {
    check notificationConsumer->subscribe();
    while true {
        var msg = notificationConsumer->next();
        if (msg is json) {
            check sendNotification(msg);
        }
    }
}
