from fastapi import APIRouter, HTTPException, Depends
from app.schemas.order import OrderCreate, OrderStatusUpdate
from app.services import order_service
from app.dependencies.authentication import require_role

router = APIRouter(prefix="/orders", tags=["Orders"])


# POST: Place a new order (Authenticated user only)
@router.post("/")
def create_order(order_data: OrderCreate, customer=Depends(require_role("user"))):
    try:
        # Get the authenticated customer's integer user_id
        customer_id = customer["user_id"]

        # Create the order
        result = order_service.create_order(
            dish_id=order_data.dish_id, customer_id=customer_id
        )

        return {"message": "Order placed successfully", "order": result}

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error placing order: {str(e)}")


# GET: Retrieve orders received by the authenticated chef
@router.get("/chef-orders")
def get_chef_orders(chef=Depends(require_role("chef"))):
    try:
        chef_id = chef["user_id"]

        orders = order_service.get_orders_by_chef(chef_id)

        return {"chef_id": chef_id, "total_orders": len(orders), "orders": orders}

    except Exception as e:
        raise HTTPException(
            status_code=500, detail=f"Error retrieving chef orders: {str(e)}"
        )


# PATCH: Accept or reject an order (Chef only)
@router.patch("/{order_id}/status")
def change_order_status(
    order_id: int, status_data: OrderStatusUpdate, chef=Depends(require_role("chef"))
):
    try:
        result = order_service.update_order_status(
            order_id, chef["user_id"], status_data.status
        )

        return {"message": f"Order {status_data.status} successfully", "order": result}

    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error updating order: {str(e)}")


@router.get("/my-orders")
def get_my_orders(customer=Depends(require_role("user"))):
    try:
        orders = order_service.get_orders_by_customer(customer["user_id"])

        return {
            "message": "Your orders retrieved successfully",
            "customer_id": customer["user_id"],
            "total_orders": len(orders),
            "orders": orders,
        }

    except Exception:
        raise HTTPException(status_code=500, detail="Failed to retrieve your orders.")
