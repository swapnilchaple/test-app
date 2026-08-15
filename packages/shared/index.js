export function log(service, msg) {
    console.log(`[${service}] ${new Date().toISOString()} ${msg}`);
}