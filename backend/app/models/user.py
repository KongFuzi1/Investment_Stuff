"""
User models
"""
from sqlalchemy import Column, String, Boolean, ForeignKey, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid

from ..core.database import Base


class Isik(Base):
    """Person (Isik)"""
    __tablename__ = "isik"
    
    isiku_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(150), nullable=False)
    isikukood = Column(String(13), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    telefon = Column(String(20), nullable=False)
    created_at = Column(Text, server_default=func.now())
    updated_at = Column(Text, server_default=func.now())
    
    # Relationships
    kasutaja = relationship("Kasutaja", back_populates="isik", uselist=False)


class Kasutaja(Base):
    """User account (Kasutaja)"""
    __tablename__ = "kasutaja"
    
    kasutaja_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    isiku_id = Column(UUID(as_uuid=True), ForeignKey("isik.isiku_id"), unique=True, nullable=False)
    kasutajanimi = Column(String(50), unique=True)
    parooli_rasi = Column(String(255), nullable=False)  # Hashed password
    alates = Column(Text, server_default=func.now())
    kuni = Column(Text)
    on_aktiivne = Column(Boolean, nullable=False, default=True)
    created_at = Column(Text, server_default=func.now())
    updated_at = Column(Text, server_default=func.now())
    
    # Relationships
    isik = relationship("Isik", back_populates="kasutaja")
    portfellid = relationship("Portfell", back_populates="kasutaja")
    kasutajagrupid = relationship("KasutajaGrupis", back_populates="kasutaja")


class Kasutajagrupp(Base):
    """User group (Kasutajagrupp)"""
    __tablename__ = "kasutajagrupp"
    
    kasutajagrupp_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(50), unique=True, nullable=False)
    kirjeldus = Column(String(255))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    kasutajad = relationship("KasutajaGrupis", back_populates="kasutajagrupp")
    tegevused = relationship("KasutajagrupiTegevus", back_populates="kasutajagrupp")


class KasutajaGrupis(Base):
    """User in group (Kasutaja grupis)"""
    __tablename__ = "kasutaja_grupis"
    
    kasutaja_grupis_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    kasutajagrupp_id = Column(UUID(as_uuid=True), ForeignKey("kasutajagrupp.kasutajagrupp_id"), nullable=False)
    kasutaja_id = Column(UUID(as_uuid=True), ForeignKey("kasutaja.kasutaja_id"), nullable=False)
    alates = Column(Text, server_default=func.now())
    kuni = Column(Text)
    
    # Relationships
    kasutajagrupp = relationship("Kasutajagrupp", back_populates="kasutajad")
    kasutaja = relationship("Kasutaja", back_populates="kasutajagrupid")


class Tegevus(Base):
    """Action/Permission (Tegevus)"""
    __tablename__ = "tegevus"
    
    tegevus_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(100), unique=True, nullable=False)
    kirjeldus = Column(String(255))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    kasutajagrupid = relationship("KasutajagrupiTegevus", back_populates="tegevus")


class KasutajagrupiTegevus(Base):
    """Group permission (Kasutajagrupi tegevus)"""
    __tablename__ = "kasutajagrupi_tegevus"
    
    kasutajagrupi_tegevus_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    kasutajagrupp_id = Column(UUID(as_uuid=True), ForeignKey("kasutajagrupp.kasutajagrupp_id"), nullable=False)
    tegevus_id = Column(UUID(as_uuid=True), ForeignKey("tegevus.tegevus_id"), nullable=False)
    portfell_id = Column(UUID(as_uuid=True), ForeignKey("portfell.portfell_id"))
    alates = Column(Text, server_default=func.now())
    kuni = Column(Text)
    
    # Relationships
    kasutajagrupp = relationship("Kasutajagrupp", back_populates="tegevused")
    tegevus = relationship("Tegevus", back_populates="kasutajagrupid")
    portfell = relationship("Portfell", foreign_keys=[portfell_id])

