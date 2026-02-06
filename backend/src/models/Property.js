const mongoose = require('mongoose');

const propertySchema = new mongoose.Schema({
    title: {
        type: String,
        required: [true, 'Please add a title'],
        trim: true,
        maxlength: [100, 'Title cannot be more than 100 characters']
    },
    description: {
        type: String,
        required: [true, 'Please add a description']
    },
    type: {
        type: String,
        required: true,
        enum: ['apartment', 'house', 'commercial', 'land', 'garage', 'office', 'warehouse']
    },
    price: {
        type: Number,
        required: [true, 'Please add a price']
    },
    city: {
        type: String,
        required: [true, 'Please add a city']
    },
    address: {
        type: String,
        required: [true, 'Please add an address']
    },
    images: {
        type: [String],
        default: []
    },
    mainImageIndex: {
        type: Number,
        default: 0
    },
    ownerId: {
        type: mongoose.Schema.ObjectId,
        ref: 'User',
        required: true
    },
    contactDetails: {
        name: { type: String, default: '' },
        phone: { type: String, default: '' },
        whatsapp: { type: String, default: '' },
        email: { type: String, default: '' }
    },
    status: {
        type: String,
        enum: ['active', 'blocked', 'rented', 'pending', 'rejected'],
        default: 'active'
    },
    viewsCount: { type: Number, default: 0 },
    favoritesCount: { type: Number, default: 0 },
    amenities: {
        type: [String],
        default: []
    },
    detailedAmenities: {
        wifi: { type: Boolean, default: false },
        furniture: { type: Boolean, default: false },
        airConditioning: { type: Boolean, default: false },
        balcony: { type: Boolean, default: false },
        elevator: { type: Boolean, default: false },
        parking: { type: Boolean, default: false },
        kidsAllowed: { type: Boolean, default: false }
    },
    rooms: { type: Number },
    bedrooms: { type: Number },
    bathrooms: { type: Number },
    area: { type: Number },
    district: { type: String, default: '' },
    // Map and Location fields
    location: { type: String, default: '' }, // For backward compatibility or display (city + address)
    addressText: { type: String, default: '' }, // Full formatted address from geocoding
    coordinates: {
        lat: { type: Number },
        lng: { type: Number }
    },
    currency: { type: String, default: '₸', enum: ['₸', '$', '€', '₽'] },
    rentalType: { type: String, default: 'long-term', enum: ['long-term', 'daily'] },
    floor: { type: Number },
    totalFloors: { type: Number },
    yearBuilt: { type: Number },
    isFurnished: { type: Boolean, default: false },
    petsAllowed: { type: Boolean, default: false },
    createdAt: {
        type: Date,
        default: Date.now
    }
});

// Create index for search
propertySchema.index({ title: 'text', description: 'text', city: 'text' });

// Create 2dsphere index for geospatial queries (radius search)
propertySchema.index({ 'coordinates': '2dsphere' });

module.exports = mongoose.model('Property', propertySchema);
