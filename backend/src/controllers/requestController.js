const RentalRequest = require('../models/RentalRequest');
const Property = require('../models/Property');
const Chat = require('../models/Chat');
const User = require('../models/User');

// @desc    Create a rental request
// @route   POST /api/requests
// @access  Private (Tenant)
exports.createRequest = async (req, res) => {
    try {
        const { propertyId, message } = req.body;
        const tenantId = req.user.id;

        const property = await Property.findById(propertyId);
        if (!property) {
            return res.status(404).json({ message: 'Property not found' });
        }

        // Check if request already exists
        const existingRequest = await RentalRequest.findOne({
            propertyId,
            tenantId
        });

        if (existingRequest) {
            return res.status(400).json({ message: 'Request already sent for this property' });
        }

        const rentalRequest = await RentalRequest.create({
            propertyId,
            tenantId,
            landlordId: property.ownerId,
            message
        });

        res.status(201).json(rentalRequest);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Get requests for current user (Tenant or Landlord)
// @route   GET /api/requests
// @access  Private
exports.getRequests = async (req, res) => {
    try {
        let query = {};
        if (req.user.role === 'tenant') {
            query = { tenantId: req.user.id };
        } else if (req.user.role === 'landlord') {
            query = { landlordId: req.user.id };
        } else if (req.user.role === 'admin') {
            query = {}; // Admin sees all
        }

        const requests = await RentalRequest.find(query)
            .populate('propertyId', 'title address price')
            .populate('tenantId', 'fullName email')
            .populate('landlordId', 'fullName email');

        res.status(200).json(requests);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Update request status (Approve/Reject)
// @route   PUT /api/requests/:id
// @access  Private (Landlord)
exports.updateRequestStatus = async (req, res) => {
    try {
        const { status } = req.body; // approved or rejected
        const requestId = req.params.id;

        const request = await RentalRequest.findById(requestId);

        if (!request) {
            return res.status(404).json({ message: 'Request not found' });
        }

        if (request.landlordId.toString() !== req.user.id && req.user.role !== 'admin') {
            return res.status(403).json({ message: 'Not authorized' });
        }

        request.status = status;
        await request.save();

        if (status === 'approved') {
            // Auto create chat if approved
            const existingChat = await Chat.findOne({
                propertyId: request.propertyId,
                tenantId: request.tenantId,
                landlordId: request.landlordId
            });

            if (!existingChat) {
                await Chat.create({
                    propertyId: request.propertyId,
                    tenantId: request.tenantId,
                    landlordId: request.landlordId
                });
            }
        }

        res.status(200).json(request);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};
