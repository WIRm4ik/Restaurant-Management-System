package hi.classwork.restaurant;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.AfterAll;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import java.sql.*;
import java.util.UUID;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import java.net.*;
import java.net.http.*;
import com.fasterxml.jackson.databind.*;

@SpringBootTest(webEnvironment=SpringBootTest.WebEnvironment.RANDOM_PORT)
class ApiTest {
    private static final String database="RestaurantTest_"+UUID.randomUUID().toString().replace("-","");
    private static final String server=System.getenv().getOrDefault("TEST_SERVER","localhost:14330");
    private static final String url="jdbc:sqlserver://"+server+";encrypt=true;trustServerCertificate=true;databaseName=";
    private static final String password=System.getenv().getOrDefault("DB_PASSWORD","TavolaLocal2026!");

    private static void execute(String sql) throws SQLException {
        try (Connection connection=DriverManager.getConnection(url+"master","sa",password);
             Statement statement=connection.createStatement()) {
            statement.execute(sql);
        }
    }

    @DynamicPropertySource
    static void prepare(DynamicPropertyRegistry properties) throws SQLException {
        execute("CREATE DATABASE "+database);
        properties.add("spring.datasource.url",()->url+database);
        properties.add("spring.datasource.password",()->password);
    }

    @AfterAll
    static void cleanup() throws SQLException {
        execute("ALTER DATABASE "+database+" SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE "+database);
    }

    @LocalServerPort int port;
    final HttpClient client=HttpClient.newBuilder().cookieHandler(new CookieManager(null,CookiePolicy.ACCEPT_ALL)).build();

    JsonNode call(String path,String json,int expected) throws Exception {
        var request=HttpRequest.newBuilder(URI.create("http://127.0.0.1:"+port+"/api/"+path));
        if(json!=null) request.header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(json));
        var response=client.send(request.build(),HttpResponse.BodyHandlers.ofString());
        assertEquals(expected,response.statusCode(),response.body());
        return new ObjectMapper().readTree(response.body());
    }

    @Test void authorization() throws Exception {
        call("login","{\"email\":\"ivan@mail.com\",\"password\":\"wrong\"}",400);
        call("cart","{\"dish\":1,\"delta\":1}",403);
        call("login","{\"email\":\"ivan@mail.com\",\"password\":\"Demo123!\"}",200);
        call("dishes","{}",403);
        call("logout","{}",200);
        call("checkout","{}",403);
    }

    @Test void registration() throws Exception {
        String input="""
            {"name":"Антон","email":"New@Example.org","password":"Example123!",
             "confirmation":"Example123!","role":"Администратор"}
            """;
        call("register",input.replace("New@Example.org","wrong"),400);
        call("register",input.replace("Example123!","short"),400);
        call("register",input.replaceFirst("Example123!","Other123!"),400);
        var account=call("register",input,200);
        assertEquals("Клиент",account.get("role").asText());
        assertEquals(account,call("state",null,200).get("user"));
        call("dishes","{}",403);
        call("logout","{}",200);
        call("register",input.replace("New@Example.org","new@example.org"),400);
        assertEquals(account,call("login","{\"email\":\"new@example.org\",\"password\":\"Example123!\"}",200));
    }

    @Test void importAndCheckout() throws Exception {
        call("login","{\"email\":\"admin@restaurant.com\",\"password\":\"Demo123!\"}",200);
        JsonNode state=call("state",null,200);
        assertEquals(8,state.get("orders").size());
        assertEquals(16,state.get("items").size());
        for(var order:state.get("orders")) {
            int sum=0;
            for(var item:state.get("items"))
                if(order.get("orderid").equals(item.get("orderid"))) sum+=item.get("quantity").asInt()*item.get("unitprice").asInt();
            assertEquals(sum,order.get("amount").asInt());
        }
        call("login","{\"email\":\"ivan@mail.com\",\"password\":\"Demo123!\"}",200);
        String checkout="{\"table\":1,\"method\":\"Карта\"}";
        call("checkout",checkout,400);
        call("cart","{\"dish\":1,\"delta\":2}",200);
        call("checkout","{\"table\":4,\"method\":\"Карта\"}",400);
        assertEquals(2,call("state",null,200).get("cart").get("1").asInt());
        int id=call("checkout",checkout,200).asInt();
        var result=call("state",null,200);
        assertTrue(result.get("cart").isEmpty());
        assertEquals(id,result.get("orders").get(0).get("orderid").asInt());
    }
}
