package pt.belavida.api;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.context.ActiveProfiles;
import pt.belavida.api.service.EmailService;

@SpringBootTest
@ActiveProfiles("test")
class ApiApplicationTests {

    // EmailService usa JavaMail — mockado para não tentar ligar ao SMTP durante o contexto
    @MockitoBean
    EmailService emailService;

    @Test
    void contextLoads() {
    }

}
