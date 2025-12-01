"""
Financial instruments models
"""
from sqlalchemy import Column, String, Boolean, Numeric, ForeignKey, Date, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid

from ..core.database import Base


class Finantsvara(Base):
    """Financial asset (Finantsvara)"""
    __tablename__ = "finantsvara"
    
    finantsvara_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    isin = Column(String(15), unique=True)
    nimi = Column(String(100), nullable=False)
    kirjeldus = Column(String(512))
    emitent = Column(String(100))
    on_aktiivne = Column(Boolean, nullable=False, default=True)
    varatyyp_id = Column(UUID(as_uuid=True), ForeignKey("vara_tyyp.varatyyp_id"), nullable=False)
    created_at = Column(Text, server_default=func.now())
    updated_at = Column(Text, server_default=func.now())
    
    # Relationships
    varatyyp = relationship("VaraTyyp", back_populates="finantsvarad")
    finantsvarad_borsil = relationship("FinantsvaraBorsil", back_populates="finantsvara")
    tehingud = relationship("Tehing", back_populates="finantsvara")
    positsioonid = relationship("FinantsvaraPortfellis", back_populates="finantsvara")
    tulud = relationship("Tulu", back_populates="finantsvara")


class FinantsvaraBorsil(Base):
    """Financial asset on exchange (Finantsvara börsil)"""
    __tablename__ = "finantsvara_borsil"
    
    finantsvara_borsil_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    finantsvara_id = Column(UUID(as_uuid=True), ForeignKey("finantsvara.finantsvara_id"), nullable=False)
    bors_id = Column(UUID(as_uuid=True), ForeignKey("bors.bors_id"), nullable=False)
    kaubeldava_ticker = Column(String(10))
    listimise_kuupaev = Column(Date)
    kaubeldav_valuuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    finantsvara = relationship("Finantsvara", back_populates="finantsvarad_borsil")
    bors = relationship("Bors", back_populates="finantsvarad_borsil")
    kaubeldav_valuuta = relationship("Valuuta", foreign_keys=[kaubeldav_valuuta_id])
    turuhinnad = relationship("Turuhind", back_populates="finantsvara_borsil")


class Turuhind(Base):
    """Market price (Turuhind)"""
    __tablename__ = "turuhind"
    
    turuhind_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    finantsvara_borsil_id = Column(UUID(as_uuid=True), ForeignKey("finantsvara_borsil.finantsvara_borsil_id"), nullable=False)
    vaatlemise_aeg = Column(Text, nullable=False)  # TIMESTAMPTZ
    hind = Column(Numeric(12, 4), nullable=False)
    allikas = Column(String(100))
    valuuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    finantsvara_borsil = relationship("FinantsvaraBorsil", back_populates="turuhinnad")
    valuuta = relationship("Valuuta", back_populates="turuhinnad")


class Valuutakurss(Base):
    """Exchange rate (Valuutakurss)"""
    __tablename__ = "valuutakurss"
    
    valuutakurss_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    laehtevaluuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    sihtvaluuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    aeg = Column(Text, nullable=False)  # TIMESTAMPTZ
    kurss = Column(Numeric(12, 6), nullable=False)
    allikas = Column(String(50))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    laehtevaluuta = relationship("Valuuta", foreign_keys=[laehtevaluuta_id], back_populates="valuutakursid")
    sihtvaluuta = relationship("Valuuta", foreign_keys=[sihtvaluuta_id], back_populates="sihtvaluutakursid")
    tehingud = relationship("Tehing", back_populates="valuutakurss")

