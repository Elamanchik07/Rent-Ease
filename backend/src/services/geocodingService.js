const axios = require('axios');

const GOOGLE_MAPS_API_KEY = process.env.GOOGLE_MAPS_API_KEY;
const GEOCODING_BASE_URL = 'https://maps.googleapis.com/maps/api/geocode/json';

/**
 * Reverse geocode: coordinates -> address
 */
async function reverseGeocode(lat, lng) {
    try {
        const response = await axios.get(GEOCODING_BASE_URL, {
            params: {
                latlng: `${lat},${lng}`,
                key: GOOGLE_MAPS_API_KEY,
                language: 'ru'
            }
        });

        if (response.data.status === 'OK' && response.data.results.length > 0) {
            const result = response.data.results[0];
            const addressComponents = result.address_components;

            // Extract city and district
            let city = '';
            let district = '';

            for (const component of addressComponents) {
                if (component.types.includes('locality')) {
                    city = component.long_name;
                }
                if (component.types.includes('sublocality') || component.types.includes('sublocality_level_1')) {
                    district = component.long_name;
                }
            }

            return {
                success: true,
                addressText: result.formatted_address,
                city: city || 'Неизвестно',
                district: district || '',
                coordinates: { lat, lng }
            };
        }

        return { success: false, error: 'Адрес не найден' };
    } catch (error) {
        console.error('Reverse geocoding error:', error.message);
        return { success: false, error: error.message };
    }
}

/**
 * Forward geocode: address -> coordinates
 */
async function forwardGeocode(address) {
    try {
        const response = await axios.get(GEOCODING_BASE_URL, {
            params: {
                address: address,
                key: GOOGLE_MAPS_API_KEY,
                language: 'ru'
            }
        });

        if (response.data.status === 'OK' && response.data.results.length > 0) {
            const result = response.data.results[0];
            const location = result.geometry.location;

            return {
                success: true,
                coordinates: { lat: location.lat, lng: location.lng },
                addressText: result.formatted_address
            };
        }

        return { success: false, error: 'Координаты не найдены' };
    } catch (error) {
        console.error('Forward geocoding error:', error.message);
        return { success: false, error: error.message };
    }
}

module.exports = {
    reverseGeocode,
    forwardGeocode
};
