import {Typography, Container} from '@mui/material';

export default function Home() {
    return (
        <>
            <Container sx={{mt: 4}}>
                <Typography variant="h4" gutterBottom>
                    Prueba Individual
                </Typography>
                <Typography>
                    Jhon Arteaga
                </Typography>
                <br/>
            </Container>
        </>
    );
}
