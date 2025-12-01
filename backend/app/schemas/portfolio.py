"""
Portfolio schemas
"""
from pydantic import BaseModel, Field
from typing import Optional
from datetime import datetime
from uuid import UUID


class PortfolioBase(BaseModel):
    """Base portfolio schema"""
    nimi: str = Field(..., max_length=50, description="Portfolio name")
    kirjeldus: Optional[str] = Field(None, max_length=512, description="Portfolio description")
    riski_tase: str = Field("MOODNE", description="Risk level: MADAL, MOODNE, KARGE, AGGRESSIIVNE")
    on_aktiivne: bool = Field(True, description="Is portfolio active")
    pohivaluuta_id: UUID = Field(..., description="Base currency ID")


class PortfolioCreate(PortfolioBase):
    """Schema for creating a portfolio"""
    kasutaja_id: UUID = Field(..., description="User ID")


class PortfolioUpdate(BaseModel):
    """Schema for updating a portfolio"""
    nimi: Optional[str] = Field(None, max_length=50)
    kirjeldus: Optional[str] = Field(None, max_length=512)
    riski_tase: Optional[str] = None
    on_aktiivne: Optional[bool] = None
    pohivaluuta_id: Optional[UUID] = None


class PortfolioResponse(PortfolioBase):
    """Schema for portfolio response"""
    portfell_id: UUID
    kasutaja_id: UUID
    created_at: str
    updated_at: str
    
    class Config:
        from_attributes = True

