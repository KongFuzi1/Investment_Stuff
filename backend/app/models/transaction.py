"""
Transaction models
"""
from sqlalchemy import Column, String, Numeric, ForeignKey, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid

from ..core.database import Base


class Tehing(Base):
    """Transaction (Tehing)"""
    __tablename__ = "tehing"
    
    tehing_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    portfell_id = Column(UUID(as_uuid=True), ForeignKey("portfell.portfell_id"), nullable=False)
    finantsvara_id = Column(UUID(as_uuid=True), ForeignKey("finantsvara.finantsvara_id"), nullable=False)
    maakler_id = Column(UUID(as_uuid=True), ForeignKey("maakler.maakler_id"), nullable=False)
    tehingu_tyyp_id = Column(UUID(as_uuid=True), ForeignKey("tehingu_tyyp.tehingu_tyyp_id"))
    tehingu_tegemise_aeg = Column(Text, nullable=False)  # TIMESTAMPTZ
    kogus = Column(Numeric(12, 6), nullable=False)
    yhiku_hind = Column(Numeric(12, 4), nullable=False)
    valuuta_id = Column(UUID(as_uuid=True), ForeignKey("valuuta.valuuta_id"), nullable=False)
    vahendustasu = Column(Numeric(12, 4), default=0)
    valuutakurss_id = Column(UUID(as_uuid=True), ForeignKey("valuutakurss.valuutakurss_id"))
    staatus = Column(String(50), default="KINNITATUD")
    komentaar = Column(String(500))
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    portfell = relationship("Portfell", back_populates="tehingud")
    finantsvara = relationship("Finantsvara", back_populates="tehingud")
    maakler = relationship("Maakler", back_populates="tehingud")
    tehingu_tyyp = relationship("TehinguTyyp", back_populates="tehingud")
    valuuta = relationship("Valuuta", foreign_keys=[valuuta_id])
    valuutakurss = relationship("Valuutakurss", back_populates="tehingud")
    ostu_seosed = relationship("Transaktsiooniseos", foreign_keys="Transaktsiooniseos.ostu_tehing_id", back_populates="ostu_tehing")
    muugi_seosed = relationship("Transaktsiooniseos", foreign_keys="Transaktsiooniseos.muugi_tehing_id", back_populates="muugi_tehing")


class Transaktsiooniseos(Base):
    """Transaction link for FIFO cost basis (Transaktsiooniseos)"""
    __tablename__ = "transaktsiooniseos"
    
    transaktsiooniseos_id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    ostu_tehing_id = Column(UUID(as_uuid=True), ForeignKey("tehing.tehing_id"), nullable=False)
    muugi_tehing_id = Column(UUID(as_uuid=True), ForeignKey("tehing.tehing_id"), nullable=False)
    kasutatud_kogus = Column(Numeric(12, 6), nullable=False)
    created_at = Column(Text, server_default=func.now())
    
    # Relationships
    ostu_tehing = relationship("Tehing", foreign_keys=[ostu_tehing_id], back_populates="ostu_seosed")
    muugi_tehing = relationship("Tehing", foreign_keys=[muugi_tehing_id], back_populates="muugi_seosed")
    tulud = relationship("Tulu", back_populates="transaktsiooniseos")

