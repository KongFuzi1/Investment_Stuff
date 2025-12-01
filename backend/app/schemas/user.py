"""
User schemas
"""
from pydantic import BaseModel, EmailStr, Field
from typing import Optional
from uuid import UUID


class UserBase(BaseModel):
    """Base user schema"""
    nimi: str = Field(..., max_length=150, description="Full name")
    isikukood: str = Field(..., max_length=13, description="Personal ID code")
    email: EmailStr = Field(..., description="Email address")
    telefon: str = Field(..., max_length=20, description="Phone number")
    kasutajanimi: Optional[str] = Field(None, max_length=50, description="Username")


class UserCreate(UserBase):
    """Schema for creating a user"""
    parool: str = Field(..., min_length=8, description="Password (will be hashed)")


class UserUpdate(BaseModel):
    """Schema for updating a user"""
    nimi: Optional[str] = None
    telefon: Optional[str] = None
    email: Optional[EmailStr] = None
    on_aktiivne: Optional[bool] = None


class UserResponse(UserBase):
    """Schema for user response"""
    isiku_id: UUID
    kasutaja_id: UUID
    on_aktiivne: bool
    created_at: str
    updated_at: str
    
    class Config:
        from_attributes = True

