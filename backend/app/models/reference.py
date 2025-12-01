"""
Reference data models
"""
from sqlalchemy import Column, String, Boolean, Numeric, ForeignKey, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid

from ..core.database import Base


class Valuuta(Base):
    """Currency (Valuuta)"""
    __tablename__ = "valuuta"
    
    valuuta_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    kood = Column(String(3), unique=True, nullable=False)  # EUR, USD, etc.
    nimi = Column(String(50), nullable=False)
    symb = Column(String(5))  # €, $, etc.
    on_aktiivne = Column(Boolean, nullable=False, default=True)
    created_at = Column(Text, server_default=func.now())
    updated_at = Column(Text, server_default=func.now())
    
    # Relationships
    borsid = relationship("Bors", back_populates="valuuta")
    portfellid = relationship("Portfell", back_populates="pohivaluuta")
    turuhinnad = relationship("Turuhind", back_populates="valuuta")
    tehingud_valuuta = relationship("Tehing", foreign_keys="Tehing.valuuta_id")
    valuutakursid = relationship("Valuutakurss", foreign_keys="Valuutakurss.laehtevaluuta_id", back_populates="laehtevaluuta")
    sihtvaluutakursid = relationship("Valuutakurss", foreign_keys="Valuutakurss.sihtvaluuta_id", back_populates="sihtvaluuta")


class VaraTyyp(Base):
    """Asset type (Vara tüüp)"""
    __tablename__ = "vara_tyyp"
    
    varatyyp_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    kood = Column(String(20), unique=True, nullable=False)  # AKTSIA, ETF, etc.
    nimi = Column(String(50), nullable=False)
    kirjeldus = Column(String(255))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    finantsvarad = relationship("Finantsvara", back_populates="varatyyp")


class Bors(Base):
    """Exchange (Börs)"""
    __tablename__ = "bors"
    
    bors_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(50), nullable=False)
    riigi_kood = Column(String(3))
    koduleht = Column(String(255))
    on_aktiivne = Column(Boolean, nullable=False, default=True)
    valuuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    valuuta = relationship("Valuuta", back_populates="borsid")
    finantsvarad_borsil = relationship("FinantsvaraBorsil", back_populates="bors")


class Maakler(Base):
    """Broker (Maakler)"""
    __tablename__ = "maakler"
    
    maakler_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(100), nullable=False)
    koduleht = Column(String(100))
    kontakt_email = Column(String(100))
    standard_komisjonitasu = Column(Numeric(8, 4))
    on_aktiivne = Column(Boolean, nullable=False, default=True)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    tehingud = relationship("Tehing", back_populates="maakler")


class TehinguTyyp(Base):
    """Transaction type (Tehingu tüüp)"""
    __tablename__ = "tehingu_tyyp"
    
    tehingu_tyyp_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(50), unique=True, nullable=False)  # Ost, Müük, etc.
    kirjeldus = Column(String(255))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    tehingud = relationship("Tehing", back_populates="tehingu_tyyp")


class TuluTyyp(Base):
    """Income type (Tulu tüüp)"""
    __tablename__ = "tulu_tyyp"
    
    tulu_tyyp_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(50), unique=True, nullable=False)  # Dividend, Intress, etc.
    kirjeldus = Column(String(255))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    tulud = relationship("Tulu", back_populates="tulu_tyyp")


class MaksuTyyp(Base):
    """Tax type (Maksu tüüp)"""
    __tablename__ = "maksu_tyyp"
    
    maksu_tyyp_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    nimi = Column(String(50), unique=True, nullable=False)  # Tulumaks, etc.
    maksumaar = Column(Numeric(5, 2), nullable=False)
    kirjeldus = Column(String(500))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    maksustatud_tulud = relationship("MaksustatudTulu", back_populates="maksu_tyyp")

