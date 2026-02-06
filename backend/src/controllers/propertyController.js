const Property = require('../models/Property');
const ViewHistory = require('../models/ViewHistory');

// @desc    Get all properties
// @route   GET /api/properties
// @access  Public
exports.getProperties = async (req, res) => {
    try {
        // Build filter object
        let filter = {};

        // Default filter should be status active unless admin
        if (!req.user || req.user.role !== 'admin') {
            filter.status = 'active';
        } else {
            // Admin can filter by status
            if (req.query.status) {
                filter.status = req.query.status;
            }
        }

        // Text search
        if (req.query.search) {
            filter.$text = { $search: req.query.search };
        }

        // City filter
        if (req.query.city) {
            filter.city = { $regex: req.query.city, $options: 'i' };
        }

        // District filter
        if (req.query.district) {
            filter.district = { $regex: req.query.district, $options: 'i' };
        }

        // Property type filter
        if (req.query.type) {
            filter.type = req.query.type;
        }

        // Rental type filter
        if (req.query.rentalType) {
            filter.rentalType = req.query.rentalType;
        }

        // Price range filters
        if (req.query.minPrice || req.query.maxPrice) {
            filter.price = {};
            if (req.query.minPrice) {
                filter.price.$gte = parseFloat(req.query.minPrice);
            }
            if (req.query.maxPrice) {
                filter.price.$lte = parseFloat(req.query.maxPrice);
            }
        }

        // Area range filters
        if (req.query.minArea || req.query.maxArea) {
            filter.area = {};
            if (req.query.minArea) {
                filter.area.$gte = parseFloat(req.query.minArea);
            }
            if (req.query.maxArea) {
                filter.area.$lte = parseFloat(req.query.maxArea);
            }
        }

        // Floor range filters
        if (req.query.minFloor || req.query.maxFloor) {
            filter.floor = {};
            if (req.query.minFloor) {
                filter.floor.$gte = parseInt(req.query.minFloor);
            }
            if (req.query.maxFloor) {
                filter.floor.$lte = parseInt(req.query.maxFloor);
            }
        }

        // Rooms filter - supports comma-separated values like "2,3,4"
        if (req.query.rooms) {
            const roomsArray = req.query.rooms.split(',').map(r => parseInt(r.trim()));
            filter.rooms = { $in: roomsArray };
        }

        // Boolean filters
        if (req.query.isFurnished !== undefined) {
            filter.isFurnished = req.query.isFurnished === 'true';
        }

        if (req.query.petsAllowed !== undefined) {
            filter.petsAllowed = req.query.petsAllowed === 'true';
        }

        // Only with photos filter
        if (req.query.withPhotos === 'true') {
            filter.images = { $exists: true, $ne: [] };
        }

        // Build query with populated owner data
        let query = Property.find(filter).populate('ownerId', 'fullName email role phone whatsapp');

        // Sort
        if (req.query.sort) {
            const sortBy = req.query.sort.split(',').join(' ');
            query = query.sort(sortBy);
        } else {
            query = query.sort('-createdAt');
        }

        // Pagination
        const page = parseInt(req.query.page, 10) || 1;
        const limit = parseInt(req.query.limit, 10) || 100;
        const startIndex = (page - 1) * limit;
        const endIndex = page * limit;
        const total = await Property.countDocuments(filter);

        query = query.skip(startIndex).limit(limit);

        // Execute query
        const properties = await query;

        // Pagination result
        const pagination = {};

        if (endIndex < total) {
            pagination.next = {
                page: page + 1,
                limit
            };
        }

        if (startIndex > 0) {
            pagination.prev = {
                page: page - 1,
                limit
            };
        }

        res.status(200).json({
            success: true,
            count: properties.length,
            total,
            pagination,
            data: properties
        });
    } catch (error) {
        console.error('❌ Error fetching properties:', error.message);
        console.error('Stack:', error.stack);
        res.status(500).json({
            success: false,
            message: 'Ошибка сервера при загрузке объявлений',
            error: process.env.NODE_ENV === 'development' ? error.message : 'Internal server error'
        });
    }
};

// @desc    Get single property
// @route   GET /api/properties/:id
// @access  Public
exports.getProperty = async (req, res) => {
    try {
        const property = await Property.findById(req.params.id).populate('ownerId', 'fullName email role phone whatsapp');

        if (!property) {
            return res.status(404).json({ message: 'Property not found' });
        }

        // Increment views count
        property.viewsCount += 1;
        await property.save({ validateBeforeSave: false });

        // Record ViewHistory if user is authenticated
        if (req.user) {
            const startOfDay = new Date();
            startOfDay.setHours(0, 0, 0, 0);

            const existingView = await ViewHistory.findOne({
                userId: req.user.id,
                propertyId: property.id,
                viewedAt: { $gte: startOfDay }
            });

            if (!existingView) {
                await ViewHistory.create({
                    userId: req.user.id,
                    propertyId: property.id
                });
            }
        }

        res.status(200).json({ data: property });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Create new property
// @route   POST /api/properties
// @access  Private (Landlord/Admin)
exports.createProperty = async (req, res) => {
    try {
        const { title, description, type, price, city, address, area, rooms } = req.body;

        // Input validation
        if (!title || title.trim() === '') {
            return res.status(400).json({ message: 'Название объявления обязательно' });
        }

        if (!description || description.trim() === '') {
            return res.status(400).json({ message: 'Описание обязательно' });
        }

        if (!type || type.trim() === '') {
            return res.status(400).json({ message: 'Тип недвижимости обязателен' });
        }

        if (!price || price <= 0) {
            return res.status(400).json({ message: 'Цена должна быть больше нуля' });
        }

        if (!city || city.trim() === '') {
            return res.status(400).json({ message: 'Город обязателен' });
        }

        if (!address || address.trim() === '') {
            return res.status(400).json({ message: 'Адрес обязателен' });
        }

        // Sanitize text inputs
        req.body.title = title.trim();
        req.body.description = description.trim();
        req.body.city = city.trim();
        req.body.address = address.trim();

        // Check for duplicates - same title, address, and owner
        const existingProperty = await Property.findOne({
            title: req.body.title,
            address: req.body.address,
            ownerId: req.user.id,
            status: { $ne: 'deleted' } // Don't count deleted properties
        });

        if (existingProperty) {
            return res.status(400).json({
                message: 'Объявление с таким названием и адресом уже существует. Проверьте свои объявления.'
            });
        }

        // Add user to req.body
        req.body.ownerId = req.user.id;

        // Create property
        const property = await Property.create(req.body);

        // Populate owner data before returning
        await property.populate('ownerId', 'fullName email role phone whatsapp');

        console.log(`✅ Property created successfully: ${property.title} (ID: ${property._id})`);

        res.status(201).json({
            success: true,
            data: property
        });
    } catch (error) {
        console.error('Error creating property:', error);

        // Handle validation errors from Mongoose
        if (error.name === 'ValidationError') {
            const messages = Object.values(error.errors).map(err => err.message);
            return res.status(400).json({ message: messages.join(', ') });
        }

        res.status(400).json({ message: error.message || 'Ошибка при создании объявления' });
    }
};

// @desc    Update property
// @route   PUT /api/properties/:id
// @access  Private (Owner/Admin)
exports.updateProperty = async (req, res) => {
    try {
        let property = await Property.findById(req.params.id);

        if (!property) {
            return res.status(404).json({ message: 'Property not found' });
        }

        // Make sure user is property owner
        if (property.ownerId.toString() !== req.user.id && req.user.role !== 'admin') {
            return res.status(403).json({ message: `User ${req.user.id} is not authorized to update this property` });
        }

        property = await Property.findByIdAndUpdate(req.params.id, req.body, {
            new: true,
            runValidators: true
        });

        res.status(200).json({ success: true, data: property });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Delete property
// @route   DELETE /api/properties/:id
// @access  Private (Owner/Admin)
exports.deleteProperty = async (req, res) => {
    try {
        // Using findOneAndDelete to trigger any middleware if needed (not here but good practice)
        const property = await Property.findById(req.params.id);

        if (!property) {
            return res.status(404).json({ message: 'Property not found' });
        }

        // Make sure user is property owner
        if (property.ownerId.toString() !== req.user.id && req.user.role !== 'admin') {
            return res.status(403).json({ message: `User ${req.user.id} is not authorized to delete this property` });
        }

        await property.deleteOne();

        res.status(200).json({ success: true, data: {} });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Get recently viewed properties
// @route   GET /api/properties/history/viewed
// @access  Private
exports.getRecentlyViewed = async (req, res) => {
    try {
        const ViewHistory = require('../models/ViewHistory');
        const history = await ViewHistory.find({ userId: req.user.id })
            .sort('-viewedAt')
            .limit(20)
            .populate({
                path: 'propertyId',
                populate: { path: 'ownerId', select: 'fullName email role phone whatsapp' }
            });

        const uniqueProperties = [];
        const seenIds = new Set();
        for (const h of history) {
            if (h.propertyId && !seenIds.has(h.propertyId.id)) {
                uniqueProperties.push(h.propertyId);
                seenIds.add(h.propertyId.id);
            }
        }

        res.status(200).json({
            success: true,
            count: uniqueProperties.length,
            data: uniqueProperties
        });
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};
