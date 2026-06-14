const http = require('http');

const credentials = Buffer
    .from('admin:password')
    .toString('base64');

const requestConfig = {
    hostname: 'localhost',
    port: 5984,
    method: 'GET',
    headers: {
        Authorization: `Basic ${credentials}`
    }
};

console.log('Listening for database changes...');

function startListener(sequence = 0) {
    const config = {
        ...requestConfig,
        path: `/music/_changes?feed=longpoll&include_docs=true&since=${sequence}`
    };

    const request = http.request(config, response => {
        let body = '';

        response.on('data', chunk => {
            body += chunk;
        });

        response.on('end', () => {
            try {
                const result = JSON.parse(body);

                if (Array.isArray(result.results)) {
                    for (const item of result.results) {
                        console.log(
                            `Updated document: ${item.id}, sequence: ${item.seq}`
                        );

                        if (item.doc?.name) {
                            console.log(`Name: ${item.doc.name}`);
                        }
                    }

                    startListener(result.last_seq);
                }
            } catch (error) {
                console.error('Response processing error:', error.message);

                setTimeout(() => {
                    startListener(sequence);
                }, 5000);
            }
        });
    });

    request.on('error', error => {
        console.error('Connection error:', error.message);

        setTimeout(() => {
            startListener(sequence);
        }, 5000);
    });

    request.end();
}

startListener();