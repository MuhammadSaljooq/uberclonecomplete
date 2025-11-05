package com.ubermark.lambda;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import com.amazonaws.services.lambda.runtime.events.APIGatewayProxyRequestEvent;
import com.amazonaws.services.lambda.runtime.events.APIGatewayProxyResponseEvent;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.HashMap;
import java.util.Map;

/**
 * AWS Lambda Handler for Trip API endpoints
 * This is a simplified Lambda handler example
 * For production, you would integrate with your Spring Boot service
 */
public class TripHandler implements RequestHandler<APIGatewayProxyRequestEvent, APIGatewayProxyResponseEvent> {
    
    private static final ObjectMapper objectMapper = new ObjectMapper();
    
    @Override
    public APIGatewayProxyResponseEvent handleRequest(APIGatewayProxyRequestEvent input, Context context) {
        APIGatewayProxyResponseEvent response = new APIGatewayProxyResponseEvent();
        
        try {
            String httpMethod = input.getHttpMethod();
            String path = input.getPath();
            
            Map<String, String> headers = new HashMap<>();
            headers.put("Content-Type", "application/json");
            headers.put("Access-Control-Allow-Origin", "*");
            headers.put("Access-Control-Allow-Methods", "GET,POST,PUT,DELETE,OPTIONS");
            headers.put("Access-Control-Allow-Headers", "Content-Type,X-Amz-Date,Authorization,X-Api-Key");
            
            response.setHeaders(headers);
            
            // Handle different HTTP methods
            switch (httpMethod) {
                case "GET":
                    response.setStatusCode(200);
                    response.setBody("{\"message\": \"Get trips endpoint\", \"trips\": []}");
                    break;
                    
                case "POST":
                    String requestBody = input.getBody();
                    response.setStatusCode(201);
                    response.setBody("{\"message\": \"Trip created\", \"id\": 1}");
                    break;
                    
                case "OPTIONS":
                    response.setStatusCode(200);
                    response.setBody("");
                    break;
                    
                default:
                    response.setStatusCode(405);
                    response.setBody("{\"error\": \"Method not allowed\"}");
            }
            
        } catch (Exception e) {
            response.setStatusCode(500);
            response.setBody("{\"error\": \"" + e.getMessage() + "\"}");
        }
        
        return response;
    }
}

