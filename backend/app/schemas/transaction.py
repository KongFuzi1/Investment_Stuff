"""
Transaction schemas
"""
from pydantic import BaseModel, Field
from typing import Optional
from decimal import Decimal
from uuid import UUID


class TransactionBase(BaseModel):
    """Base transaction schema"""
    portfell_id: UUID = Field(..., description="Portfolio ID")
    finantsvara_id: UUID = Field(..., description="Financial asset ID")
    maakler_id: UUID = Field(..., description="Broker ID")
    tehingu_tyyp_id: Optional[UUID] = Field(None, description="Transaction type ID")
    tehingu_tegemise_aeg: str = Field(..., description="Transaction timestamp (ISO format)")
    kogus: Decimal = Field(..., description="Quantity (positive for buy, negative for sell)")
    yhiku_hind: Decimal = Field(..., description="Unit price")
    valuuta_id: UUID = Field(..., description="Currency ID")
    vahendustasu: Optional[Decimal] = Field(0, description="Brokerage fee")
    valuutakurss_id: Optional[UUID] = Field(None, description="Exchange rate ID")
    staatus: str = Field("KINNITATUD", description="Transaction status")
    komentaar: Optional[str] = Field(None, max_length=500, description="Comment")


class TransactionCreate(TransactionBase):
    """Schema for creating a transaction"""
    pass


class TransactionUpdate(BaseModel):
    """Schema for updating a transaction"""
    tehingu_tyyp_id: Optional[UUID] = None
    tehingu_tegemise_aeg: Optional[str] = None
    kogus: Optional[Decimal] = None
    yhiku_hind: Optional[Decimal] = None
    valuuta_id: Optional[UUID] = None
    vahendustasu: Optional[Decimal] = None
    valuutakurss_id: Optional[UUID] = None
    staatus: Optional[str] = None
    komentaar: Optional[str] = None


class TransactionResponse(TransactionBase):
    """Schema for transaction response"""
    tehing_id: UUID
    created_at: str
    
    class Config:
        from_attributes = True

