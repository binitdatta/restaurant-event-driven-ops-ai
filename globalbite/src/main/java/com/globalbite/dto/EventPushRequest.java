package com.globalbite.dto;

import com.globalbite.model.event.EventType;

public class EventPushRequest {
    private EventType eventType;
    private Object payload;

    public EventPushRequest() {}

    public EventType getEventType() { return eventType; }
    public void setEventType(EventType eventType) { this.eventType = eventType; }
    public Object getPayload() { return payload; }
    public void setPayload(Object payload) { this.payload = payload; }
}