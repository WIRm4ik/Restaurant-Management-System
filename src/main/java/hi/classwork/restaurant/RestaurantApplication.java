package hi.classwork.restaurant;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.transaction.support.TransactionTemplate;

@SpringBootApplication
public class RestaurantApplication {
    public static void main(String[] args) {
        SpringApplication.run(RestaurantApplication.class, args);
    }

    @Bean
    ApplicationRunner initialize(JdbcTemplate db, TransactionTemplate tx) {
        return args -> {
            int count = db.queryForObject("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME='Roles' AND TABLE_SCHEMA='dbo'", Integer.class);
            if (count == 0) {
                ResourceDatabasePopulator script = new ResourceDatabasePopulator(new ClassPathResource("init.sql"));
                script.setSqlScriptEncoding("UTF-8");
                tx.executeWithoutResult(status -> script.execute(db.getDataSource()));
            }
            System.out.println("Restaurant connected. Orders: " + db.queryForObject("SELECT COUNT(*) FROM Orders", Integer.class));
        };
    }
}
